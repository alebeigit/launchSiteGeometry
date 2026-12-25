# launchSiteGeometry

[![Tests](https://github.com/alebeigit/launchSiteGeometry/actions/workflows/tests.yml/badge.svg)](https://github.com/alebeigit/launchSiteGeometry/actions/workflows/tests.yml)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2022a%2B-blue.svg)](#requirements)
[![License](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)
[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=alebeigit/launchSiteGeometry&file=examples/quickStart.m)

<p align="center"><img src="images/cover.png" width="480" alt="Cover: Launch Site Geometry, the globe with the orbit plane through Cape Canaveral, the relation cos i = cos phi sin Az, and the contents of these notes"></p>

The geometry of launching into orbit from a site on the Earth, in MATLAB. The `lsg` package relates the latitude of a launch site, the launch azimuth and the inclination of the orbit, and builds on that relation: which orbits each site reaches directly and within its range-safety sector, the speed gained from the Earth's rotation, the ground track of the first revolution, the daily launch windows into a given orbit plane or toward another planet, and the cost of a plane change when the site cannot reach the orbit directly.

The notebook [launchSiteGeometry.ipynb](launchSiteGeometry.ipynb) is a set of lecture notes on the subject. It derives each equation, discusses each figure, and shows the `lsg` call that reproduces it. GitHub shows it with every figure.

**Launch from Cape Canaveral at azimuth 45°.** The trace of the orbit plane, the site's East–North–Up frame, and the three angles: azimuth Az at the site, latitude φ and inclination i at the Earth's center. The view looks along the line of nodes, where i appears in nearly true size.

<img src="images/globe_cape_canaveral.png" width="400" alt="Translucent globe with the orbit plane through Cape Canaveral, the site's frame, the launch direction, and the angles Az, phi and i">

**The launch azimuth sweeps a full turn.** Left: the orbit plane, its normal ĥ, and the site's range-safety sector shaded in its horizontal plane (azimuths 32° to 111°). Right: the inclination, cos i = cos φ sin Az, smallest due East (i = φ) and largest due West (i = 180° − φ); shaded, the same safety sector, over which the curve is thick: the inclinations Cape Canaveral reaches within that safety sector, 28.5° to 62.3°.

![Animation: the launch azimuth sweeps from 0 to 355 degrees at Cape Canaveral, with the orbit plane and the range-safety sector on the globe and the inclination against the azimuth](images/azimuth_sweep.gif)

**The orbit normal, from the side.** The same sweep, seen from the West of the site. The normal ĥ = r̂ × v̂ is perpendicular to r̂ for every azimuth, so it turns in the plane through the Earth's center perpendicular to r̂ (the disc, seen nearly edge-on). That plane meets the site's meridian along N̂, at the angle |φ| from ẑ: ĥ never comes closer to ẑ than |φ| (due East) nor goes farther than 180° − |φ| (due West), the bounds of the inclination.

![Animation: side view of the Earth from the West of Cape Canaveral; as the launch azimuth turns, the orbit normal turns in the plane through the Earth's center perpendicular to the site's radius, and its angle i from the Earth's axis stays between phi and 180 degrees minus phi](images/normal_sweep.gif)

- [Requirements](#requirements)
- [Quick start](#quick-start)
- [The notebook](#the-notebook)
- [Model and scope](#model-and-scope)
- [Repository structure](#repository-structure)
- [Functions](#functions)
- [Data](#data)
- [Conventions](#conventions)
- [Theory](#theory)
- [Tests](#tests)
- [Figures](#figures)
- [References](#references)
- [License](#license)

## Requirements

- MATLAB R2022a or later (developed and tested on R2023a). No toolboxes.
- [plotAngleArc3d](https://github.com/alebeigit/plotAngleArc3d), for the angle arcs of `lsg.plotGlobe`, `lsg.animateAzimuth` and `lsg.animateNormal`. Every other function works without it, `lsg.plotGlobe` with several azimuths included. Version 2.2.0 or later. Clone it beside this repository:

```
git clone https://github.com/alebeigit/plotAngleArc3d.git
git clone https://github.com/alebeigit/launchSiteGeometry.git
```

## Quick start

To try the package in a browser, without installing anything, press **Open in MATLAB Online** at the top of this page (it asks for a MathWorks account) and run the script that opens, [examples/quickStart.m](examples/quickStart.m). It holds the calls below.

From the folder that holds both clones, add both repositories to the path (the package folder `+lsg` must not be added itself):

```matlab
addpath("launchSiteGeometry", "plotAngleArc3d")
```

Then:

```matlab
sys  = lsg.loadSites();                                  % Earth constants and 22 launch sites
cape = sys.sites("Cape Canaveral", :);

% 1. Inclination from latitude and azimuth, and the inverse
inc = rad2deg(lsg.inclination(cape.lat, deg2rad(45)))                    % 51.59 deg
[azAsc, azDesc] = lsg.launchAzimuth(cape.lat, deg2rad(51.6));
rad2deg([azAsc azDesc])                                                    % 44.99 and 135.01 deg

% 2. Inclinations each site reaches, without and with its range-safety sector
r = lsg.inclinationRange(sys, ["Kourou" "Cape Canaveral" "Vandenberg"]);
r.Variables = rad2deg(r.Variables)

% 3. Speed gained from the Earth's rotation on a 200 km orbit, and Earth-fixed azimuth
e = sys.earth;
[gain, azRel] = lsg.rotationGain(cape.lat, azAsc, sqrt(e.mu/(e.radius + 200)), e.omega*e.radius);
[1000*gain rad2deg(azRel)]                                                 % 283 m/s, 42.79 deg

% 4. Launch windows from Baikonur into i = 51.6 deg, node at 120 deg, on one day
w = lsg.launchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13))
% w.safe: is the azimuth in the site's range-safety sector? Here only for the ascending pass

% 5. Figures
figure;  lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45));   % needs plotAngleArc3d
figure;  lsg.plotReachMap(sys);
```

Every function has a help header with inputs, outputs, units and sources: `help lsg.inclination`.

## The notebook

[launchSiteGeometry.ipynb](launchSiteGeometry.ipynb) is saved with its outputs, so GitHub shows it with every figure. The links of its table of contents work in Jupyter, not in GitHub's preview. Its sections:

1. The relation between inclination, latitude and azimuth
2. Clairaut's relation: no orbit below the site's latitude
3. The inverse relation and its symmetries
4. Which site reaches which orbit
5. The Earth's rotation
6. Range safety and ground tracks
7. Launch windows
8. Plane change when the site cannot reach the orbit
9. Interplanetary launch windows

To run it, install JupyterLab and MathWorks' MATLAB kernel for Jupyter into Python 3.8 or later, then open the notebook from the repository folder:

```
python -m pip install jupyterlab jupyter-matlab-proxy
python -m jupyter lab launchSiteGeometry.ipynb
```

The kernel starts the MATLAB installed on the computer. If MATLAB is licensed on that computer, set the environment variable `MWI_USE_EXISTING_LICENSE=True` before starting JupyterLab; otherwise the kernel asks for a MathWorks sign-in. The notebook looks for plotAngleArc3d beside the repository, as in [Requirements](#requirements).

## Model and scope

- Spherical Earth, turning uniformly about its axis.
- Two-body motion and impulsive maneuvers.
- The orbit is entered directly above the launch site, at the launch instant: the ascent is not modeled. The launch azimuth is the azimuth of the inertial velocity at injection.

In scope:

- inclination from latitude and azimuth, and the two azimuths that give an inclination, each checked against the site's range-safety sector;
- the inclinations a site reaches, without and with its range-safety sector;
- the speed gained from the Earth's rotation, exact and to second order, and the Earth-fixed azimuth;
- the ground track of a circular orbit entered above a site;
- the position of the site in the orbit plane, Greenwich mean sidereal time, and the daily launch windows into a given plane;
- the cost of a single-impulse plane change, alone or combined with a change of speed;
- the daily launch windows toward a given departure asymptote: launch azimuth against time, and arc from the site to the asymptote.

Out of scope: the interplanetary transfer that gives the asymptote, ascent trajectories (and with them turns during the ascent, *doglegs*, which reach planes outside a site's safety sector, and the time from liftoff to injection), the Earth's oblateness (J2 nodal regression), atmospheric drag, the geodetic Earth.

The site latitudes of the data file are those printed by Vallado (2013), used unchanged on the sphere. The geodetic and the geocentric latitude of a point differ by at most 0.19° (at 45°), so treating one as the other shifts a latitude by at most 0.19°. By cos i = cos φ sin Az, an error in latitude changes the inclination by at most as much.

## Repository structure

```
+lsg/                       the library (MATLAB package: call as lsg.name)
  loadSites.m               read the Earth constants and the launch sites from a file or a struct
  topocentricFrame.m        kernel: East, North and Up unit vectors at a point of the sphere
  inclination.m             kernel: inclination from latitude and launch azimuth
  launchAzimuth.m           kernel: the two launch azimuths of an inclination
  siteInPlane.m             kernel: argument of latitude of the site, and its angle from the node
  rotationGain.m            kernel: speed gained from the Earth's rotation, Earth-fixed azimuth
  groundTrack.m             kernel: ground track of a circular orbit entered above a site
  planeChangeDv.m           kernel: single impulse that changes speed and plane together
  siderealTime.m            kernel: Greenwich mean sidereal time
  asymptoteAzimuth.m        kernel: launch azimuth toward a departure asymptote, and arc to it
  inclinationRange.m        inclinations each site reaches, without and with its safety sector
  launchWindows.m           launch times of one day into a given orbit plane
  interplanetaryWindows.m   launch windows of one day toward a departure asymptote
  plotGlobe.m               orbit planes through a site on the globe (3D)
  plotAzimuthCurves.m       inclination against launch azimuth, one curve per site
  plotReachMap.m            which inclinations each site reaches
  plotRotationGain.m        speed gained from the Earth's rotation, and azimuth shift
  plotAngles.m              schematic of the angles of the ground track and of the launch window
  plotRangeSafety.m         range-safety sectors and first-revolution ground tracks on a world map
  plotLaunchWindows.m       the windows of one day, and their spacing against latitude
  plotPlaneChange.m         cost of making each site's lowest orbit equatorial
  plotDeparture.m           schematic of a departure: parking orbit, hyperbola and asymptote
  plotInterplanetaryWindows.m  the windows of one day toward an asymptote, and the azimuth against time
  animateAzimuth.m          animated GIF of a full turn of the launch azimuth
  animateNormal.m           animated GIF of the same turn, the orbit normal seen from the side
  private/                  coastlines, safety sectors, shared figure style, site names and colors, arrows, schematic globe, GIF writing
data/
  launch_sites.json         Earth constants and 22 launch sites, 18 with a range-safety sector, with sources
  coastlines.json           coastlines of the maps and globes (Natural Earth, public domain)
tests/
  testKernels.m             identities and unit tests of the kernels and the loader (17 tests)
  testProducts.m            reachable inclinations, sidereal time, launch and interplanetary windows (11 tests)
  testLiterature.m          published examples and tables, reproduced (9 tests)
  testPlots.m               the figures, their legends and labels, the animations (22 tests)
examples/
  quickStart.m              the calls of Quick start, ready to run
  exportReadmeImages.m      saves the images of this README
  exportCover.m             saves the cover and the repository's social preview
images/                     the README images (made by the two export scripts in examples/)
launchSiteGeometry.ipynb    lecture notes with every figure and number reproduced by lsg
.github/workflows/
  tests.yml                 runs the tests on GitHub Actions
CHANGELOG.md
LICENSE
README.md
```

The library has four layers. A function calls the layers above its own and, within its layer, other functions of that layer (`groundTrack` calls `inclination`, `animateAzimuth` calls `plotGlobe`); nothing calls a layer below it.

```
data (JSON) -> lsg.loadSites
kernels     topocentricFrame, inclination, launchAzimuth, siteInPlane, rotationGain,
            groundTrack, planeChangeDv, siderealTime, asymptoteAzimuth
            pure functions of numbers; all the physics is here
products    inclinationRange, launchWindows, interplanetaryWindows
            compose the kernels for named sites
plotting    plotGlobe, plotAzimuthCurves, plotReachMap, plotRotationGain,
            plotAngles, plotRangeSafety, plotLaunchWindows, plotPlaneChange,
            plotDeparture, plotInterplanetaryWindows, animateAzimuth, animateNormal
            draw the products in one style (LaTeX text, one palette);
            change no global graphics default
```

## Functions

| Function | Inputs | Output |
|---|---|---|
| `lsg.loadSites(src)` | file name, path or struct (default: `launch_sites.json`) | `sys`: Earth constants, table of sites |
| `lsg.topocentricFrame(lat, lon)` | numbers or arrays | `[E, N, U]`, 3 × n |
| `lsg.inclination(lat, az)` | numbers or arrays | `inc` |
| `lsg.launchAzimuth(lat, inc, azMin, azMax)` | numbers or arrays; the safety sector only for the last two outputs | `[azAsc, azDesc, safeAsc, safeDesc]` |
| `lsg.siteInPlane(lat, az)` | numbers or arrays | `[u, raU]` |
| `lsg.rotationGain(lat, az, v, vEq)` | numbers or arrays | `[gain, azRel, vRel]` |
| `lsg.groundTrack(lat0, lon0, az, t, n, omega)` | site, azimuth, times, mean motion, rotation rate | `[lat, lon]` |
| `lsg.planeChangeDv(v1, v2, dInc)` | numbers or arrays | `dv` |
| `lsg.siderealTime(t)` | `datetime` (UTC) | `theta` |
| `lsg.asymptoteAzimuth(lat, dec, x)` | numbers or arrays; `x`: right ascension of the site minus that of the asymptote | `[az, arc]` |
| `lsg.inclinationRange(sys, names)` | sites | table: `lat, incMin, incMax, incMinSafe, incMaxSafe` |
| `lsg.launchWindows(sys, site, inc, raan, day)` | one site, one orbit plane, one UTC day | table: `time, pass, azimuth, safe` |
| `lsg.interplanetaryWindows(sys, site, ra, dec, day, Azimuths=)` | one site, one asymptote, one UTC day | table: `way, open, close, azOpen, azClose, arcOpen, arcClose` |
| `lsg.plotGlobe(sys, site, az, Axes=, View=)` | one site, one or more azimuths | axes |
| `lsg.plotAzimuthCurves(sys, names, Axes=)` | sites | axes |
| `lsg.plotReachMap(sys, names, Axes=)` | sites | axes |
| `lsg.plotRotationGain(sys, names, Altitude=, Parent=)` | sites | three axes |
| `lsg.plotAngles(Parent=)` | none | two axes |
| `lsg.plotRangeSafety(sys, names, Altitude=, Axes=)` | sites | axes |
| `lsg.plotLaunchWindows(sys, site, inc, raan, day, Sites=, Parent=)` | as `launchWindows` | two axes |
| `lsg.plotPlaneChange(sys, names, Altitude=, Axes=)` | sites | axes |
| `lsg.plotDeparture(Parent=)` | none | two axes |
| `lsg.plotInterplanetaryWindows(sys, site, ra, dec, day, Azimuths=, Parent=)` | as `interplanetaryWindows` | two axes |
| `lsg.animateAzimuth(sys, site, file, Azimuths=, View=, Size=, DelayTime=)` | one site, a GIF file | file name |
| `lsg.animateNormal(sys, site, file, Azimuths=, View=, Size=, DelayTime=)` | one site, a GIF file | file name |

`sys` can always be a loaded system, a file name or a struct. Sites are named as in the data file (`sys.sites.Properties.RowNames`).

## Data

`data/launch_sites.json` holds the Earth constants and 22 launch sites, 18 of them with a range-safety sector, all from Vallado (2013):

```
sys.earth.mu        398600.4418 km^3/s^2   gravitational parameter
sys.earth.radius    6378.137 km            equatorial radius
sys.earth.omega     7.292115e-5 rad/s      rotation rate
sys.sites           table, one row per site: lat, lon, azMin, azMax [rad], note
```

The sites and their safety sectors come from Vallado (2013), Table 6-2. Dombarovsky, Hammaguira, Svobodny and Yavne have no safety sector there; Hammaguira and Svobodny are marked as closed. The safety sectors are range rules of their time, not a statement of what each site flies today: in 2020 a launch from Cape Canaveral flew South into a polar orbit, outside the tabulated safety sector, the first to do so since 1969: Clark (2020).

A safety sector runs clockwise from `azMin` to `azMax`. It limits the Earth-fixed azimuth, the direction flown over the ground; as Vallado does to compute the inclination limits of his table, the library applies it to the inertial azimuth, which differs by a few degrees. This shifts the limits to higher inclinations by 2° to 3°: read as Earth-fixed headings on a 200 km orbit, the same safety sectors give at most 60.1° instead of 62.3° from Cape Canaveral, and 65.3° to 105.8° instead of 67.3° to 107.9° from Vandenberg.

The inclination limits printed in that table are not stored: `lsg.inclinationRange` computes them from the latitude and the safety sector, and for three sites (San Marco, Sriharikota, Xichang) the printed limits do not follow from the printed safety sectors. Sriharikota's safety sector, 100° to 290°, is not plausible: it contains due South, over Sri Lanka, and due West, over India; it is kept as printed and left out of the figures. The signs of Alcantara's latitude and Hammaguira's longitude are corrected (the table prints them as North and East), and Kwajalein's minimum azimuth, printed as −15°, is stored as 345°; the file's notes record each change.

`lsg.launchAzimuth` and `lsg.launchWindows` tell which azimuths lie in the safety sector (`safeAsc`, `safeDesc`; column `safe`). For a site without one the answer is false: no listed safety sector contains the azimuth, not that the launch is forbidden. `lsg.interplanetaryWindows` needs a safety sector, or the allowed azimuths in its place.

A custom file or struct with the same fields can be passed to `lsg.loadSites`. The text fields are optional, and a site without a safety sector gives neither `azMin` nor `azMax`.

`data/coastlines.json` holds the coastlines drawn on the maps and globes: Natural Earth's 1:110m coastline, public domain, in degrees rounded to 0.01°.

## Conventions

- Angles in radians in every function; the figures show degrees.
- Latitude positive North, longitude positive East.
- Azimuth measured from North toward East, in [0, 2π). The launch azimuth is that of the inertial velocity at injection; `lsg.rotationGain` gives the corresponding Earth-fixed azimuth.
- Inertial angles: right ascension (counted from the vernal equinox, or from the ascending node), argument of latitude, inclination, launch azimuth. Earth-fixed angles: longitude (counted from Greenwich) and the azimuth `azRel`. Latitude is the same in both frames; the Greenwich sidereal time is the angle between them. Right ascensions and declinations refer to the equinox and the equator of date: those given in the J2000 frame need the precession, on both angles (Section 9 of the notebook, and the help of `lsg.interplanetaryWindows`).
- Distances in km, speeds in km/s, times in s, unless a help header says otherwise.
- Inclination in [0, π]: prograde orbits below π/2, retrograde above.

## Theory

With φ the site latitude, Az the launch azimuth, i the inclination, u₀ the argument of latitude of the site, α_u its right ascension counted from the ascending node, λ₀ its longitude, α∞ and δ∞ the right ascension and declination of the departure asymptote, and u∞ its argument of latitude; the numbers are those of the notebook:

| | Equation | Function |
|---|---|---|
| (4) | cos i = cos φ sin Az | `inclination` |
| (5) | \|φ\| ≤ i ≤ 180° − \|φ\| | `inclinationRange` |
| (9) | Az_asc = asin(cos i / cos φ) mod 360°, Az_desc = 180° − asin(cos i / cos φ) | `launchAzimuth` |
| (21), (18) | u₀ = atan2(sin φ, cos φ cos Az), α_u = atan2(cos i sin u₀, cos u₀) | `siteInPlane` |
| (19) | λ(t) = λ₀ + α_u(u) − α_u(u₀) − ω_E (t − t₀) | `groundTrack` |
| (22) | window when θ_G(t) = (Ω + α_u − λ₀) mod 360° | `launchWindows` |
| (24) | time between windows: (180° − 2α_u,asc)/ω_E from ascending to descending, (180° + 2α_u,asc)/ω_E back, sin α_u,asc = tan φ / tan i | `plotLaunchWindows` |
| (14) | gain ≈ v_eq cos i − (v_eq² / 2v)(cos² φ − cos² i) | `rotationGain` (exact form) |
| (25) | Δv = √((v₂ − v₁)² + 4 v₁ v₂ sin²(Δi/2)) | `planeChangeDv` |
| (31) | window toward an asymptote when θ_G(t) = (α∞ + α_u(u₀) − α_u(u∞) − λ₀) mod 360°, sin u∞ = sin δ∞ / sin i | `interplanetaryWindows` |
| (32) | Az = atan2(−cos δ∞ sin x, cos φ sin δ∞ − sin φ cos δ∞ cos x), or Az + 180°, with x = θ_G + λ₀ − α∞ | `asymptoteAzimuth` |

(4) holds for any flight-path angle: a radial velocity does not change the orbit plane. It is Clairaut's relation for the great circle of the orbit, so the orbit never flies farther from the equator than min(i, 180° − i), which gives (5). The notebook derives every equation and discusses each figure.

## Tests

From the repository folder, with plotAngleArc3d on the path:

```matlab
results = runtests("tests")
```

59 tests pass in MATLAB R2023a; a GitHub Actions workflow runs them on R2022a and the latest release at every push to `main` and on every pull request. Without plotAngleArc3d, the six tests that need it (the globe with one azimuth, and the animations) are skipped, marked incomplete, and the other 53 pass; on GitHub Actions they fail instead.

| File | What is checked |
|---|---|
| `testKernels.m` | With the equation numbers above: (4) against the angular momentum of the injection state; the inclination is constant along the ground track; the symmetries and bounds of (4); (9) inverts (4) and its limits; the azimuths inside and outside the safety sector, its ends included; (21) and (18) against the orbit elements of the injection state; the rotation gain and the Earth-fixed azimuth against velocity vectors; the ground track against the rotated orbit; (25) against velocity vectors; (32) against the plane of the site and the asymptote; the frame; the data loader, with incomplete and invalid custom sites |
| `testLiterature.m` | Curtis (2005), Example 6.10 and Problem 6.30 (launch azimuths, and the one Vandenberg's safety sector allows); Vallado (2013), Table 6-2 (the inclination limits of the 15 sites whose printed limits follow from their safety sectors), Example 6-4 (plane change) and Example 6-7 (plane change split between two burns); Clarke (1963) (azimuths that never reach an asymptote); Sergeyevsky, Snyder & Cunniff (1983), Fig. 14; Ellison, Englander & McQuaide (2023), Tables 2 and 3 (predicted liftoff and node on four days); Richard & Roth (1965) and Richard, Clarke, Roth & Kirhofer (1965) (launch times to Mars, on eight trajectories, and to the Moon at several azimuths, and coast times) |
| `testProducts.m` | the reachable inclinations against dense sampling of the safety sector, for every safety sector shape; sidereal time against Vallado (2013), Example 3-5; at each window the site lies in the orbit plane; a single window at the vertex, none beyond it; which windows lie in the safety sector; the interplanetary windows against the plane through the site and the asymptote, and against sampling every minute, for every safety sector shape; an asymptote at the zenith, two openings in one day, invalid azimuths |
| `testPlots.m` | no legend or label covers a curve, marker or reference line, nor leaves MATLAB's default window; every text is LaTeX, whatever the session's defaults, and no global graphics default changes; the globe marks one point per great circle, farthest from the equator, draws its markers in front of the whole globe, its traces translucent with arrowheads, its color scale over the site's inclinations, its angles and dotted radii from the center, hides far-side coastlines and looks along the line of nodes; the map segments, ground tracks, rotation-gain and plane-change curves and window dots equal the kernels; the traces of the interplanetary windows end at the asymptote, and the hyperbola of the schematic approaches its own; the animations write their frames at the size asked, also beyond the screen's; site names with special characters, a site at a pole and a very narrow safety sector |

## Figures

[examples/exportReadmeImages.m](examples/exportReadmeImages.m) draws the images of this README, and [examples/exportCover.m](examples/exportCover.m) its cover, in portrait and in the landscape layout of the repository's social preview. All figures are in the notebook.

**Orbit planes through a site.** Kourou (left) and Baikonur (right), azimuths every 15°: half a revolution of each trace, colored by inclination over the site's interval |φ| ≤ i ≤ 180° − |φ|, with an arrowhead in the direction of motion. The traces at Az and Az + 180° make one great circle; its triangle marks its northernmost point, on the northbound trace, and is shared by the southbound one. Every triangle lies on or north of the site's parallel: no orbit through the site has i < |φ|.

![Two globes, Kourou and Baikonur, with the traces of orbit planes through each site for azimuths every 15 degrees, colored by inclination, and triangles at the northernmost point of each great circle](images/globes_kourou_baikonur.png)

**Which site reaches which orbit.** Site latitude against inclination: a direct launch reaches the light-green wedge. Each site is a vertical segment, thick within its range-safety sector; the gray lines are constant launch azimuth. GEO: geostationary orbit; ISS: International Space Station; SSO: sun-synchronous orbit at 759 km.

![Map of site latitude against inclination, with the reachable wedge, lines of constant azimuth, five launch sites and reference orbits](images/reach_map.png)

**Range safety.** A site launches only in the azimuths whose ascent crosses the sea or empty land, where spent stages and debris fall harmlessly. The safety sectors of Cape Canaveral (east, over the Atlantic) and Vandenberg (south, over the Pacific), and the ground track of the first revolution at 200 km for each end of each safety sector, from the full dot to the hollow one. The safety sectors are those tabulated by Vallado (2013). Within them Cape Canaveral reaches up to 62.3°; Vandenberg starts at 67.3° and reaches polar and sun-synchronous orbits.

![World map with the range-safety sectors of Cape Canaveral and Vandenberg and the first-revolution ground tracks at the ends of each safety sector](images/range_safety.png)

**Launch windows.** (a) Seen from the stars, the orbit plane stays still and the Earth's rotation carries Baikonur along its parallel. The parallel crosses the trace of a plane of inclination 51.6° twice, once where the satellite heads North and once where it heads South: the two windows. (b) The time between the two windows depends only on the site latitude and the inclination; which of the two opens the shorter interval depends on the hemisphere and on whether the orbit is prograde.

![Launch windows from Baikonur: the trace of the orbit plane and the path of the site in latitude against right ascension, and the time between windows against site latitude](images/launch_windows_baikonur.png)

**Interplanetary launch windows.** An orbit is a plane, an escape is only a direction: the orbit plane can turn about the departure asymptote as the Earth turns, and the window lasts hours instead of an instant. The windows from Cape Canaveral for the first day of the 2027 launch period studied for Dragonfly by Ellison, Englander & McQuaide (2023); the launch is now planned for July 2028: NASA (2024). Real windows are shorter: the launcher must carry propellant for the worst azimuth it accepts. (a) Seen from the stars, the site (thick while a window is open) and the orbits to the asymptote when each window opens and closes. (b) The launch azimuth against the time of day; a window is open while it lies in the safety sector.

![Interplanetary launch windows from Cape Canaveral: the orbits from the path of the site to the departure asymptote, and the launch azimuth against the time of day, inside the safety sector for two windows](images/interplanetary_windows_dragonfly.png)

## References

- Bate, R. R., Mueller, D. D., & White, J. E. (1971). *Fundamentals of Astrodynamics*. Dover. Sec. 2.15.
- Battin, R. H. (1999). *An Introduction to the Mathematics and Methods of Astrodynamics*, rev. ed. AIAA. Sec. 11.5.
- Clark, S. (2020). *SpaceX Launches First Polar Orbit Mission from Florida in Decades*. Spaceflight Now. https://spaceflightnow.com/2020/08/31/spacex-launches-first-polar-orbit-mission-from-florida-in-decades/ (accessed 2026-12-15).
- Clarke, V. C., Jr. (1963). Design of Lunar and Interplanetary Ascent Trajectories. *AIAA Journal*, 1(7), 1559–1567. https://doi.org/10.2514/3.1856
- Curtis, H. D. (2005). *Orbital Mechanics for Engineering Students*. Elsevier. Eqs. (6.21), (6.24); Sec. 6.9; Examples 4.7, 6.10; Problem 6.30.
- Ellison, D. H., Englander, J. A., & McQuaide, M. E. (2023). *Dragonfly Preliminary Launch Targeting*. AAS Paper 23-223. Eqs. (1)–(27); Tables 2–3.
- Larson, W. J., & Wertz, J. R. (Eds.) (1999). *Space Mission Analysis and Design*, 3rd ed. Microcosm Press. Sec. 6.4; Fig. 6-5.
- NASA (2024). *NASA Awards Launch Services Contract for Dragonfly Mission*. https://www.nasa.gov/news-release/nasa-awards-launch-services-contract-for-dragonfly-mission/ (accessed 2026-12-24).
- Natural Earth. *1:110m Physical Vectors, Coastline*. Public domain. https://www.naturalearthdata.com/ (accessed 2026-12-13).
- Prussing, J. E., & Conway, B. A. (1993). *Orbital Mechanics*. Oxford University Press. Sec. 6.6.
- Richard, R. J., Clarke, V. C., Jr., Roth, R. Y., & Kirhofer, W. E. (1965). *Earth–Moon Trajectories, 1965–70*. JPL Technical Report 32-503, Rev. 1. Pp. v–xxi, 3.
- Richard, R. J., & Roth, R. Y. (1965). *Earth–Mars Trajectories, 1971*. JPL Technical Memorandum 33-100, Vol. 4, Part D. Pp. xi–xiii, xxiv–xxv, 2181, 2550.
- Sergeyevsky, A. B., Snyder, G. C., & Cunniff, R. A. (1983). *Interplanetary Mission Design Handbook, Volume I, Part 2: Earth to Mars Ballistic Mission Opportunities, 1990–2005*. JPL Publication 82-43. Pp. 9–18.
- Tortora, P., & Palli, A. (2019). *Dispense di Fondamenti di Meccanica Orbitale*. Università di Bologna. Secs. 3.7–3.8.
- Vallado, D. A. (2013). *Fundamentals of Astrodynamics and Applications*, 4th ed. Microcosm Press. Eqs. (3-47), (3-88), (6-11)–(6-17); Table 6-2; Examples 3-5, 6-4, 6-7.
- Wakker, K. F. (2015). *Fundamentals of Astrodynamics*. TU Delft Library. Ch. 16; Sec. 18.2.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
