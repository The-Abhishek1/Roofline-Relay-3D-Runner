# Online Cup service

The game uses this Python service for shared weekly rankings and friend challenges. Player profiles, posted finishes, and invites are kept in one SQLite file. Two players see the same standings when their games connect to the same service.

## Run locally

From the game project, start the service.

```sh
python3 server/online_cup.py --database ./online_cup.sqlite3
```

On the same computer, open **Events → Online Cup** and enter `http://127.0.0.1:8787`. Pick a display name, connect, and start a ranked race. After finishing, choose **Post online**, then **Copy friend invite** to share the invite code and server address. On a second game installation, enter the address, connect under a separate display name, and use **View invite** before starting the challenge.

## Host for other devices

Run the service on your host and place it behind an HTTPS reverse proxy. Forward the Cup base path to the Python listener. Configure the public URL in the game's Online Cup screen. To include that URL in a distributed build, set `roofline/online_endpoint` in the Godot project settings before exporting. Keep the SQLite database on persistent storage and back it up with the other application data.

`GET /healthz` returns a health check. Public HTTPS endpoints and loopback HTTP for local testing are supported by the client. The service stores display names, authenticated guest profiles, weekly results, and invite codes. The game submits a lap recording to validate the finish and the service stores the result.
