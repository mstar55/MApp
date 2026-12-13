# Interactive MApp

Flutter campus map for mobile and web.

## Run on the web

Install Flutter 3.35.6, then run `flutter pub get` and
`flutter run -d chrome`. The browser asks for location permission when you
select the location button; the map also works without location access.

## Deploy to GitHub Pages

In the repository's **Settings > Pages**, set the source to **GitHub Actions**.
Push these files to the `main` branch or run the **Deploy Flutter web to GitHub
Pages** workflow manually from the Actions tab. The workflow builds and deploys
the site at `https://mstar55.github.io/MApp/`. Pages availability depends on
the repository's visibility and GitHub plan.

The workflow builds for a project site under `/<repository-name>/`. A custom
domain or GitHub user site requires a different `--base-href`. Location access
requires HTTPS (or localhost) and the user's browser permission.

## Campus map

The web map uses MapLibre and the free, no-account OpenFreeMap public service.
It needs an internet connection and the public service has no availability
guarantee. Map data is from OpenStreetMap contributors and OpenMapTiles;
attribution is displayed on the map. Buildings are extruded only where map
footprints exist, and missing heights are illustrated with an estimate.

Pan, zoom and rotate the map; use the 2D and 3D buttons to change its tilt.
Select a marker for its details, or use **Places** to reach locations hidden by
marker collisions. Only one place is open at a time. The location button centers
on your position when it is within the campus bounds. Walking routes are not
available on the web map. Android keeps the existing map and routing.
Android builds require JDK 21 and Android SDK Platform and Build-Tools 36
because of the MapLibre dependency.

The Chat tab is a local-only, single-user scratchpad. Messages are held in memory
for the current app session, are not sent to anyone, and disappear when the app
closes or the page is reloaded. Switching to chat temporarily unloads the map;
the map resets when you return.
