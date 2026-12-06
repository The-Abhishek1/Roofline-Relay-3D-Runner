package com.rooflinerelay.android;

import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.os.SystemClock;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdListener;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.AdSize;
import com.google.android.gms.ads.AdView;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.appopen.AppOpenAd;
import com.google.android.gms.ads.interstitial.InterstitialAd;
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.FormError;
import com.google.android.ump.UserMessagingPlatform;

/** Ad and consent state is accessed only on the Android UI thread. */
final class AdMobAds {
    private static final String TAG = "RooflineAndroid";
    private static final String AD_PREFIX = "com.rooflinerelay.ads.";
    private static final long FULL_SCREEN_GAP_MS = 90_000L;
    private static final long APP_OPEN_BACKGROUND_MS = 60_000L;
    private static final long INTERSTITIAL_MAX_AGE_MS = 3_600_000L;
    private static final long APP_OPEN_MAX_AGE_MS = 14_400_000L;
    private static final int RESULTS_PER_INTERSTITIAL = 3;

    interface Listener {
        void rewardResult(int request, boolean earned, String message);
        void privacyOptions(boolean required, String message);
    }

    private final Listener listener;
    private ConsentInformation consent;
    private boolean consentUpdating;
    private boolean consentNeedsRetry;
    private boolean showingPrivacy;
    private boolean adsInitializing;
    private boolean adsInitialized;
    private boolean destroyed;
    private boolean resumed = true;
    private boolean menuVisible;
    private boolean fullScreen;
    private long pausedAt = -1L;
    private long foregroundWindowUntil;
    private long lastFullScreenAt = -FULL_SCREEN_GAP_MS;
    private int exitedResults;
    private int activeRequest;
    private int loadingRequest;
    private InterstitialAd interstitial;
    private long interstitialAt;
    private boolean interstitialLoading;
    private AppOpenAd appOpen;
    private long appOpenAt;
    private boolean appOpenLoading;
    private int consentRevision;
    private AdView banner;
    private boolean bannerLoaded;
    private boolean bannerOpened;
    private int bannerX;
    private int bannerY;
    private int bannerWidth;
    private int bannerHeight;

    AdMobAds(Listener listener) {
        this.listener = listener;
    }

    static String mode(Context context) {
        Bundle metadata = metadata(context);
        String mode = metadata.getString(AD_PREFIX + "MODE", "");
        if (metadata.getString(AD_PREFIX + "REWARDED_UNIT", "").isEmpty()) {
            return "disabled";
        }
        return "test".equals(mode) || "live".equals(mode) ? mode : "disabled";
    }

    private static Bundle metadata(Context context) {
        try {
            Bundle data = context.getPackageManager()
                .getApplicationInfo(context.getPackageName(), PackageManager.GET_META_DATA).metaData;
            return data != null ? data : Bundle.EMPTY;
        } catch (PackageManager.NameNotFoundException error) {
            Log.w(TAG, "Could not read the app's ad configuration", error);
            return Bundle.EMPTY;
        }
    }

    private static String unit(Activity activity, String format) {
        return metadata(activity).getString(AD_PREFIX + format + "_UNIT", "");
    }

    static int bannerHeight(Activity activity) {
        if ("disabled".equals(mode(activity)) || unit(activity, "BANNER").isEmpty()) {
            return 0;
        }
        int width = activity.getResources().getDisplayMetrics().widthPixels;
        return width >= AdSize.BANNER.getWidthInPixels(activity)
            ? AdSize.BANNER.getHeightInPixels(activity) : 0;
    }

    void prepare(Activity activity) {
        if (consent == null && !destroyed && !"disabled".equals(mode(activity))) {
            updateConsent(activity);
        }
    }

    void request(Activity activity, int request) {
        if (destroyed || !resumed || "disabled".equals(mode(activity))) {
            listener.rewardResult(request, false, "Rewarded ads are unavailable.");
            return;
        }
        if (activeRequest != 0 || fullScreen) {
            listener.rewardResult(request, false, "An ad is already in progress.");
            return;
        }
        activeRequest = request;
        if ((consent == null || consentNeedsRetry) && !consentUpdating && !showingPrivacy) {
            updateConsent(activity);
        } else {
            refresh(activity);
        }
    }

    void cancel(int request) {
        if (activeRequest == request) {
            activeRequest = 0;
        }
    }

    void setSurface(Activity activity, boolean menu, int x, int y, int width, int height) {
        menuVisible = menu;
        if (!menu) {
            foregroundWindowUntil = 0;
        }
        if (!menu || width <= 0 || height <= 0) {
            removeBanner();
        }
        bannerX = x;
        bannerY = y;
        bannerWidth = width;
        bannerHeight = height;
        refresh(activity);
    }

    void onResultExit(Activity activity) {
        exitedResults++;
        if (exitedResults < RESULTS_PER_INTERSTITIAL || !canShowTransition(activity)) {
            return;
        }
        if (interstitial != null && SystemClock.elapsedRealtime() - interstitialAt < INTERSTITIAL_MAX_AGE_MS) {
            InterstitialAd ad = interstitial;
            interstitial = null;
            exitedResults = 0;
            beginFullScreen();
            ad.setFullScreenContentCallback(transitionCallback(activity, "interstitial"));
            Log.i(TAG, "AdMob interstitial opened, mode=" + mode(activity));
            ad.show(activity);
        } else {
            interstitial = null;
            refresh(activity);
        }
    }

    void pause() {
        resumed = false;
        pausedAt = canStartForegroundTimer() ? SystemClock.elapsedRealtime() : -1L;
        if (banner != null) {
            banner.setVisibility(View.INVISIBLE);
            banner.pause();
        }
    }

    void resume(Activity activity) {
        resumed = true;
        if (banner != null) {
            banner.resume();
        }
        long elapsed = pausedAt >= 0 ? SystemClock.elapsedRealtime() - pausedAt : 0;
        pausedAt = -1L;
        long now = SystemClock.elapsedRealtime();
        if (elapsed >= APP_OPEN_BACKGROUND_MS && appOpen != null && now - appOpenAt < APP_OPEN_MAX_AGE_MS) {
            foregroundWindowUntil = now + 3000L;
        }
        refresh(activity);
    }

    private boolean showAppOpenIfReady(Activity activity) {
        if (foregroundWindowUntil > SystemClock.elapsedRealtime() && appOpen != null
                && canShowTransition(activity)) {
            AppOpenAd ad = appOpen;
            appOpen = null;
            foregroundWindowUntil = 0;
            beginFullScreen();
            ad.setFullScreenContentCallback(transitionCallback(activity, "app open"));
            Log.i(TAG, "AdMob app open displayed, mode=" + mode(activity));
            ad.show(activity);
            return true;
        }
        return false;
    }

    void destroy() {
        destroyed = true;
        activeRequest = 0;
        interstitial = null;
        appOpen = null;
        removeBanner();
    }

    void showPrivacyChoices(Activity activity) {
        if (destroyed || consentUpdating || showingPrivacy || fullScreen || !requiresPrivacyOptions()) {
            return;
        }
        showingPrivacy = true;
        consentRevision++;
        discardNonRewardedAds();
        UserMessagingPlatform.showPrivacyOptionsForm(activity, error -> {
            if (destroyed) {
                return;
            }
            showingPrivacy = false;
            listener.privacyOptions(requiresPrivacyOptions(),
                error == null ? "" : "Privacy choices are temporarily unavailable.");
            refresh(activity);
        });
    }

    private void updateConsent(Activity activity) {
        consentUpdating = true;
        consentRevision++;
        discardNonRewardedAds();
        consent = UserMessagingPlatform.getConsentInformation(activity.getApplicationContext());
        consent.requestConsentInfoUpdate(activity, new ConsentRequestParameters.Builder().build(),
            () -> {
                if (!destroyed) {
                    UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity,
                        error -> consentFinished(activity, error));
                }
            },
            error -> consentFinished(activity, error));
    }

    private void consentFinished(Activity activity, FormError error) {
        if (destroyed) {
            return;
        }
        consentUpdating = false;
        consentNeedsRetry = error != null;
        if (error != null) {
            Log.w(TAG, "Ad consent update: " + error.getErrorCode() + " " + error.getMessage());
        }
        listener.privacyOptions(requiresPrivacyOptions(), "");
        refresh(activity);
    }

    private boolean requiresPrivacyOptions() {
        return consent != null && consent.getPrivacyOptionsRequirementStatus()
            == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
    }

    private boolean consentAllowsAds() {
        return !consentUpdating && !showingPrivacy && consent != null && consent.canRequestAds();
    }

    private boolean canStartForegroundTimer() {
        return menuVisible && !fullScreen && !bannerOpened && activeRequest == 0
            && consentAllowsAds() && exitedResults > 0;
    }

    private boolean canShowTransition(Activity activity) {
        return !destroyed && resumed && activity.hasWindowFocus() && adsInitialized && canStartForegroundTimer()
            && SystemClock.elapsedRealtime() - lastFullScreenAt >= FULL_SCREEN_GAP_MS;
    }

    private void refresh(Activity activity) {
        if (destroyed || !resumed || consentUpdating || showingPrivacy || fullScreen) {
            return;
        }
        if (!consentAllowsAds()) {
            discardNonRewardedAds();
            finish(activeRequest, false, consentNeedsRetry
                ? "Could not check ad privacy choices. Try again."
                : "An ad is unavailable with the current privacy choices.");
            return;
        }
        if (!adsInitialized) {
            if ((menuVisible || activeRequest != 0) && !adsInitializing) {
                adsInitializing = true;
                MobileAds.initialize(activity.getApplicationContext(), status ->
                    activity.runOnUiThread(() -> {
                        adsInitializing = false;
                        adsInitialized = true;
                        refresh(activity);
                    }));
            }
            return;
        }
        if (activeRequest != 0) {
            if (loadingRequest != activeRequest) {
                loadingRequest = activeRequest;
                loadReward(activity, activeRequest);
            }
            return;
        }
        if (menuVisible && !bannerOpened && !showAppOpenIfReady(activity)) {
            updateBanner(activity);
            preloadTransitions(activity);
        }
    }

    private void discardNonRewardedAds() {
        removeBanner();
        interstitial = null;
        appOpen = null;
    }

    private void updateBanner(Activity activity) {
        int width = AdSize.BANNER.getWidthInPixels(activity);
        int height = AdSize.BANNER.getHeightInPixels(activity);
        String unit = unit(activity, "BANNER");
        if (unit.isEmpty() || bannerWidth < width || bannerHeight < height) {
            removeBanner();
            return;
        }
        FrameLayout root = activity.findViewById(android.R.id.content);
        if (root == null || root.getWidth() == 0) {
            return;
        }
        FrameLayout.LayoutParams layout = new FrameLayout.LayoutParams(width, height);
        layout.leftMargin = bannerX + (bannerWidth - width) / 2;
        layout.topMargin = bannerY + (bannerHeight - height) / 2;
        if (layout.leftMargin < 0 || layout.topMargin < 0
                || layout.leftMargin + width > root.getWidth() || layout.topMargin + height > root.getHeight()) {
            removeBanner();
            return;
        }
        if (banner != null) {
            banner.setLayoutParams(layout);
            banner.setVisibility(bannerLoaded ? View.VISIBLE : View.INVISIBLE);
            return;
        }
        AdView view = new AdView(activity);
        view.setAdUnitId(unit);
        view.setAdSize(AdSize.BANNER);
        view.setVisibility(View.INVISIBLE);
        view.setAdListener(new AdListener() {
            @Override
            public void onAdLoaded() {
                if (banner == view && !destroyed && resumed && !fullScreen && consentAllowsAds()) {
                    bannerLoaded = true;
                    view.setVisibility(View.VISIBLE);
                    Log.i(TAG, "AdMob banner loaded, mode=" + mode(activity));
                } else if (banner == view) {
                    bannerLoaded = true;
                }
            }

            @Override
            public void onAdFailedToLoad(LoadAdError error) {
                Log.w(TAG, "Banner load failed: " + error.getCode() + " " + error.getMessage());
            }

            @Override
            public void onAdOpened() {
                bannerOpened = true;
            }

            @Override
            public void onAdClosed() {
                bannerOpened = false;
            }
        });
        banner = view;
        root.addView(view, layout);
        view.loadAd(new AdRequest.Builder().build());
    }

    private void removeBanner() {
        if (banner != null) {
            ViewGroup parent = (ViewGroup) banner.getParent();
            if (parent != null) {
                parent.removeView(banner);
            }
            banner.destroy();
            banner = null;
            bannerLoaded = false;
            bannerOpened = false;
        }
    }

    private void preloadTransitions(Activity activity) {
        long now = SystemClock.elapsedRealtime();
        int revision = consentRevision;
        String interstitialUnit = unit(activity, "INTERSTITIAL");
        if (!interstitialLoading && !interstitialUnit.isEmpty()
                && (interstitial == null || now - interstitialAt >= INTERSTITIAL_MAX_AGE_MS)) {
            interstitialLoading = true;
            InterstitialAd.load(activity, interstitialUnit, new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
                @Override
                public void onAdLoaded(InterstitialAd ad) {
                    interstitialLoading = false;
                    if (!destroyed && revision == consentRevision && consentAllowsAds()) {
                        interstitial = ad;
                        interstitialAt = SystemClock.elapsedRealtime();
                        Log.i(TAG, "AdMob interstitial loaded, mode=" + mode(activity));
                    }
                }

                @Override
                public void onAdFailedToLoad(LoadAdError error) {
                    interstitialLoading = false;
                    Log.w(TAG, "Interstitial load failed: " + error.getCode() + " " + error.getMessage());
                }
            });
        }
        String appOpenUnit = unit(activity, "APP_OPEN");
        if (!appOpenLoading && !appOpenUnit.isEmpty()
                && (appOpen == null || now - appOpenAt >= APP_OPEN_MAX_AGE_MS)) {
            appOpenLoading = true;
            AppOpenAd.load(activity, appOpenUnit, new AdRequest.Builder().build(), new AppOpenAd.AppOpenAdLoadCallback() {
                @Override
                public void onAdLoaded(AppOpenAd ad) {
                    appOpenLoading = false;
                    if (!destroyed && revision == consentRevision && consentAllowsAds()) {
                        appOpen = ad;
                        appOpenAt = SystemClock.elapsedRealtime();
                        Log.i(TAG, "AdMob app open loaded, mode=" + mode(activity));
                    }
                }

                @Override
                public void onAdFailedToLoad(LoadAdError error) {
                    appOpenLoading = false;
                    Log.w(TAG, "App open load failed: " + error.getCode() + " " + error.getMessage());
                }
            });
        }
    }

    private void beginFullScreen() {
        fullScreen = true;
        lastFullScreenAt = SystemClock.elapsedRealtime();
        if (banner != null) {
            banner.setVisibility(View.INVISIBLE);
        }
    }

    private FullScreenContentCallback transitionCallback(Activity activity, String placement) {
        return new FullScreenContentCallback() {
            @Override
            public void onAdDismissedFullScreenContent() {
                fullScreen = false;
                refresh(activity);
            }

            @Override
            public void onAdFailedToShowFullScreenContent(AdError error) {
                Log.w(TAG, "AdMob " + placement + " failed to show: " + error.getCode());
                fullScreen = false;
                refresh(activity);
            }
        };
    }

    private void loadReward(Activity activity, int request) {
        RewardedAd.load(activity, unit(activity, "REWARDED"), new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
            @Override
            public void onAdFailedToLoad(LoadAdError error) {
                Log.w(TAG, "Rewarded ad load failed: " + error.getCode() + " " + error.getMessage());
                finish(request, false, "Ad unavailable. Try again.");
            }

            @Override
            public void onAdLoaded(RewardedAd ad) {
                if (destroyed || activeRequest != request) {
                    return;
                }
                if (!resumed || !activity.hasWindowFocus() || !consentAllowsAds() || fullScreen) {
                    finish(request, false, "An ad is unavailable right now. Try again.");
                    return;
                }
                Log.i(TAG, "AdMob rewarded ad loaded, mode=" + mode(activity));
                showReward(activity, ad, request);
            }
        });
    }

    private void showReward(Activity activity, RewardedAd ad, int request) {
        class AdSession extends FullScreenContentCallback {
            boolean earned;

            @Override
            public void onAdDismissedFullScreenContent() {
                fullScreen = false;
                finish(request, earned, earned ? "" : "The ad was closed before the reward.");
                refresh(activity);
            }

            @Override
            public void onAdFailedToShowFullScreenContent(AdError error) {
                Log.w(TAG, "Rewarded ad could not open: " + error.getCode());
                fullScreen = false;
                finish(request, false, "The ad could not open.");
                refresh(activity);
            }
        }
        AdSession session = new AdSession();
        beginFullScreen();
        ad.setFullScreenContentCallback(session);
        ad.show(activity, reward -> session.earned = true);
    }

    private void finish(int request, boolean earned, String message) {
        if (request != 0 && activeRequest == request) {
            activeRequest = 0;
            Log.i(TAG, "AdMob revive completed, earned=" + earned);
            listener.rewardResult(request, earned, message);
        }
    }
}
