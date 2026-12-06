package com.rooflinerelay.android;

import android.app.Activity;
import android.content.Context;
import android.util.Log;

import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class RooflineAndroid extends GodotPlugin {
    private static final String TAG = "RooflineAndroid";
    private static final String NIGHT_SHIFT = "night_shift";

    // SDK state is owned by the Android UI thread.
    private final AdMobAds ads = new AdMobAds(new AdMobAds.Listener() {
        @Override
        public void rewardResult(int request, boolean earned, String message) {
            emitSignal("reward_result", request, earned, message);
        }

        @Override
        public void privacyOptions(boolean required, String message) {
            emitSignal("privacy_options", required, message);
        }
    });
    private BillingClient billing;
    private boolean connecting;
    private ProductDetails outfitProduct;
    private ProductDetails.OneTimePurchaseOfferDetails outfitOffer;
    private boolean outfitPending;
    private int ownershipRevision;
    private boolean destroyed;
    private final Set<String> acknowledging = new HashSet<>();

    public RooflineAndroid(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "RooflineAndroid";
    }

    @Override
    public Set<SignalInfo> getPluginSignals() {
        return new HashSet<>(Arrays.asList(
            new SignalInfo("reward_result", Integer.class, Boolean.class, String.class),
            new SignalInfo("privacy_options", Boolean.class, String.class),
            new SignalInfo("store_offer", String.class, String.class),
            new SignalInfo("play_ownership", Boolean.class),
            new SignalInfo("purchase_result", String.class)));
    }

    @Override
    public void onMainResume() {
        onUi(() -> {
            ads.resume(getActivity());
            if (billing != null && billing.isReady()) {
                syncOwnership();
            }
        });
    }

    @Override
    public void onMainPause() {
        onUi(ads::pause);
    }

    @Override
    public void onMainDestroy() {
        destroyed = true;
        ads.destroy();
        if (billing != null) {
            billing.endConnection();
            billing = null;
        }
    }

    @UsedByGodot
    public String getAdsMode() {
        Context context = getContext();
        return context != null ? AdMobAds.mode(context) : "disabled";
    }

    @UsedByGodot
    public int bannerHeightPixels() {
        Activity activity = getActivity();
        return activity != null ? AdMobAds.bannerHeight(activity) : 0;
    }

    @UsedByGodot
    public void setAdSurface(boolean menu, int x, int y, int width, int height) {
        onUi(() -> ads.setSurface(getActivity(), menu, x, y, width, height));
    }

    @UsedByGodot
    public void resultExited() {
        onUi(() -> ads.onResultExit(getActivity()));
    }

    @UsedByGodot
    public void prepareAds() {
        Activity activity = getActivity();
        if (activity != null) {
            onUi(() -> ads.prepare(activity));
        }
    }

    @UsedByGodot
    public void showPrivacyChoices() {
        Activity activity = getActivity();
        if (activity != null) {
            onUi(() -> ads.showPrivacyChoices(activity));
        }
    }

    @UsedByGodot
    public void requestReward(int request) {
        Activity activity = getActivity();
        if (activity == null) {
            emitSignal("reward_result", request, false, "Rewarded ads are unavailable.");
            return;
        }
        onUi(() -> ads.request(activity, request));
    }

    @UsedByGodot
    public void cancelReward(int request) {
        onUi(() -> ads.cancel(request));
    }

    @UsedByGodot
    public void refreshStore() {
        Activity activity = getActivity();
        if (activity == null) {
            emitSignal("store_offer", "", "Google Play is unavailable.");
            return;
        }
        activity.runOnUiThread(() -> {
            if (billing == null) {
                billing = BillingClient.newBuilder(activity)
                    .setListener((result, purchases) ->
                        activity.runOnUiThread(() -> purchasesUpdated(result, purchases)))
                    .enablePendingPurchases(PendingPurchasesParams.newBuilder()
                        .enableOneTimeProducts().build())
                    .enableAutoServiceReconnection()
                    .build();
            }
            if (billing.isReady()) {
                queryStore();
            } else if (!connecting) {
                connecting = true;
                billing.startConnection(new BillingClientStateListener() {
                    @Override
                    public void onBillingSetupFinished(BillingResult result) {
                        activity.runOnUiThread(() -> {
                            connecting = false;
                            if (isOk(result)) {
                                Log.i(TAG, "Google Play Billing connected");
                                queryStore();
                            } else {
                                Log.w(TAG, "Play Billing setup: " + result.getResponseCode());
                                emitSignal("store_offer", "", "Google Play is unavailable on this device.");
                            }
                        });
                    }

                    @Override
                    public void onBillingServiceDisconnected() {
                        // The billing client reconnects when a subsequent API call needs it.
                    }
                });
            }
        });
    }

    private void queryStore() {
        QueryProductDetailsParams.Product product = QueryProductDetailsParams.Product.newBuilder()
            .setProductId(NIGHT_SHIFT)
            .setProductType(BillingClient.ProductType.INAPP)
            .build();
        billing.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder()
            .setProductList(Collections.singletonList(product)).build(), (result, details) -> onUi(() -> {
                outfitProduct = null;
                outfitOffer = null;
                if (isOk(result)) {
                    for (ProductDetails item : details.getProductDetailsList()) {
                        List<ProductDetails.OneTimePurchaseOfferDetails> offers =
                            item.getOneTimePurchaseOfferDetailsList();
                        if (NIGHT_SHIFT.equals(item.getProductId()) && offers != null && !offers.isEmpty()) {
                            outfitProduct = item;
                            outfitOffer = offers.get(0);
                            break;
                        }
                    }
                }
                if (outfitPending) {
                    emitSignal("store_offer", "", "Purchase pending in Google Play.");
                } else if (outfitOffer == null) {
                    Log.i(TAG, "Night Shift unavailable from Play Billing: " + result.getResponseCode());
                    emitSignal("store_offer", "", "Night Shift is unavailable on Google Play.");
                } else {
                    emitSignal("store_offer", outfitOffer.getFormattedPrice(), "");
                }
            }));
        syncOwnership();
    }

    @UsedByGodot
    public void buyNightShift() {
        Activity activity = getActivity();
        if (activity == null) {
            emitSignal("purchase_result", "Google Play is unavailable.");
            return;
        }
        activity.runOnUiThread(() -> {
            if (billing == null || outfitProduct == null || outfitOffer == null || outfitPending) {
                emitSignal("purchase_result", "Night Shift is unavailable on Google Play.");
                return;
            }
            BillingFlowParams.ProductDetailsParams.Builder item = BillingFlowParams.ProductDetailsParams
                .newBuilder().setProductDetails(outfitProduct);
            String token = outfitOffer.getOfferToken();
            if (token != null && !token.isEmpty()) {
                item.setOfferToken(token);
            }
            BillingResult result = billing.launchBillingFlow(activity, BillingFlowParams.newBuilder()
                .setProductDetailsParamsList(Collections.singletonList(item.build())).build());
            if (!isOk(result)) {
                purchasesUpdated(result, null);
            }
        });
    }

    private void purchasesUpdated(BillingResult result, List<Purchase> purchases) {
        int code = result.getResponseCode();
        if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
            emitSignal("purchase_result", "Checking your existing purchase.");
            syncOwnership();
        } else if (code == BillingClient.BillingResponseCode.USER_CANCELED) {
            emitSignal("purchase_result", "Purchase cancelled.");
        } else if (isOk(result) && purchases != null) {
            for (Purchase purchase : purchases) {
                if (purchase.getProducts().contains(NIGHT_SHIFT)) {
                    ++ownershipRevision;
                    processPurchase(purchase);
                    return;
                }
            }
            emitSignal("purchase_result", "Google Play did not return the outfit purchase.");
        } else {
            Log.w(TAG, "Play Billing purchase: " + code);
            emitSignal("purchase_result", "Google Play could not complete the purchase.");
        }
    }

    private void syncOwnership() {
        if (billing == null) {
            return;
        }
        int request = ++ownershipRevision;
        billing.queryPurchasesAsync(QueryPurchasesParams.newBuilder()
            .setProductType(BillingClient.ProductType.INAPP).build(), (result, purchases) -> onUi(() -> {
                if (!isOk(result) || request != ownershipRevision) {
                    return;
                }
                for (Purchase purchase : purchases) {
                    if (purchase.getProducts().contains(NIGHT_SHIFT)) {
                        processPurchase(purchase);
                        return;
                    }
                }
                if (outfitPending && outfitOffer != null) {
                    emitSignal("store_offer", outfitOffer.getFormattedPrice(), "");
                }
                outfitPending = false;
                emitSignal("play_ownership", false);
            }));
    }

    private void processPurchase(Purchase purchase) {
        if (purchase.getPurchaseState() == Purchase.PurchaseState.PENDING) {
            outfitPending = true;
            emitSignal("store_offer", "", "Purchase pending in Google Play.");
            emitSignal("purchase_result", "Purchase pending in Google Play.");
            return;
        }
        if (purchase.getPurchaseState() != Purchase.PurchaseState.PURCHASED) {
            return;
        }
        outfitPending = false;
        if (purchase.isAcknowledged()) {
            emitSignal("play_ownership", true);
            return;
        }
        String token = purchase.getPurchaseToken();
        if (!acknowledging.add(token)) {
            return;
        }
        billing.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(token).build(), result -> onUi(() -> {
                acknowledging.remove(token);
                if (isOk(result)) {
                    emitSignal("play_ownership", true);
                } else {
                    emitSignal("purchase_result", "Purchase recorded. Reopen Outfits to restore it.");
                }
            }));
    }

    private void onUi(Runnable task) {
        Activity activity = getActivity();
        if (activity != null) {
            activity.runOnUiThread(() -> {
                if (!destroyed) {
                    task.run();
                }
            });
        }
    }

    private static boolean isOk(BillingResult result) {
        return result.getResponseCode() == BillingClient.BillingResponseCode.OK;
    }
}
