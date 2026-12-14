# launchSiteGeometry

[![Tests](https://github.com/alebeigit/launchSiteGeometry/actions/workflows/tests.yml/badge.svg)](https://github.com/alebeigit/launchSiteGeometry/actions/workflows/tests.yml)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2022a%2B-blue.svg)](#requirements)
[![License](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)

<p align="center"><img src="images/cover.png" width="480" alt="Cover: Launch Site Geometry, the globe with the orbit plane through Cape Canaveral, the relation cos i = cos phi sin Az, and the contents of these notes"></p>

The geometry of launching into orbit from a site on the Earth, in MATLAB. The `lsg` package relates the latitude of a launch site, the launch azimuth and the inclination of the orbit, and builds on that relation: which orbits each site reaches directly and within its range-safety sector, the speed gained from the Earth's rotation, the ground track of the first revolution, the daily launch windows into a given orbit plane, and the cost of a plane change when the site cannot reach the orbit directly.

The notebook [launchSiteGeometry.ipynb](launchSiteGeometry.ipynb) is a set of lecture notes on the subject. It derives each equation, discusses each figure, and shows the `lsg` call that reproduces it.

**Launch from Cape Canaveral at azimuth 45°.** The trace of the orbit plane, the site's East–North–Up frame, and the three angles: azimuth Az at the site, latitude φ and inclination i at the Earth's center. The view looks along the line of nodes, where i appears in nearly true size.

<img src="images/globe_cape_canaveral.png" width="400" alt="Translucent globe with the orbit plane through Cape Canaveral, the site's frame, the launch direction, and the angles Az, phi and i">

**The launch azimuth sweeps a full turn.** Left: the orbit plane, its normal ĥ, and the site's range-safety sector shaded in its horizontal plane (azimuths 32° to 111°). Right: the inclination, cos i = cos φ sin Az, smallest due East (i = φ) and largest due West (i = 180° − φ); shaded, the same sector, over which the curve is thick: the inclinations Cape Canaveral reaches within range safety, 28.5° to 62.3°.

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
- [plotAngleArc3d](https://github.com/alebeigit/plotAngleArc3d), for the angle arcs of `lsg.plotGlobe`, `lsg.animateAzimuth` and `lsg.animateNormal`. Every other function works without it, `lsg.plotGlobe` with several azimuths included. Version 2.1.1 or later. Clone it beside this repository:

```
git clone https://github.com/alebeigit/plotAngleArc3d.git
git clone https://github.com/alebeigit/launchSiteGeometry.git
```

## Quick start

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

% 5. Figures
figure;  lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45));   % needs plotAngleArc3d
figure;  lsg.plotReachMap(sys);
```

Every function has a help header with inputs, outputs, units and sources: `help lsg.inclination`.

## The notebook

[launchSiteGeometry.ipynb](launchSiteGeometry.ipynb) is saved with its outputs, so GitHub shows it with every figure. Its sections:

1. The relation between inclination, latitude and azimuth
2. Clairaut's relation: no orbit below the site's latitude
3. The inverse relation and its symmetries
4. Which site reaches which orbit
5. The Earth's rotation
6. Range safety
7. Launch windows
8. Plane change when the site cannot reach the orbit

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

- inclination from latitude and azimuth, and the two azimuths that give an inclination;
- the inclinations a site reaches, without and with its range-safety sector;
- the speed gained from the Earth's rotation, exact and to second order, and the Earth-fixed azimuth;
- the ground track of a circular orbit entered above a site;
- the position of the site in the orbit plane, Greenwich mean sidereal time, and the daily launch windows into a given plane;
- the cost of a single-impulse plane change, alone or combined with a change of speed.

Out of scope: ascent trajectories, the Earth's oblateness (J2 nodal regression), atmospheric drag, the geodetic Earth.

The site latitudes of the data file are those printed by Vallado (2013), used unchanged on the sphere. The geodetic and the geocentric latitude of a point differ by at most 0.19° (at 45°), so treating one as the other shifts a latitude by at most 0.19°. By (R) an error in latitude changes the inclination by at most as much.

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
  inclinationRange.m        inclinations each site reaches, without and with its sector
  launchWindows.m           launch times of one day into a given orbit plane
  plotGlobe.m               orbit planes through a site on the globe (3D)
  plotAzimuthCurves.m       inclination against launch azimuth, one curve per site
  plotReachMap.m            which inclinations each site reaches
  plotRotationGain.m        speed gained from the Earth's rotation, and azimuth shift
  plotRangeSafety.m         range-safety sectors and first-revolution ground tracks on a world map
  plotLaunchWindows.m       the windows of one day, and their spacing against latitude
  plotPlaneChange.m         cost of making the orbit equatorial, against site latitude
  animateAzimuth.m          animated GIF of a full turn of the launch azimuth
  animateNormal.m           animated GIF of the same turn, the orbit normal seen from the side
  private/                  coastlines, sector test, shared figure style, site colors, arrows, GIF writing
data/
  launch_sites.json         Earth constants and 22 launch sites with their sectors, with sources
  coastlines.json           coastlines of the maps and globes (Natural Earth, public domain)
tests/
  testKernels.m             identities and unit tests of the kernels and the loader (13 tests)
  testProducts.m            reachable inclinations, sidereal time, launch windows (6 tests)
  testPlots.m               the figures, their legends and labels, the animations (15 tests)
examples/
  exportReadmeImages.m      saves the images of this README
  exportCover.m             saves the cover and the repository's social preview
images/                     the README images (made by the two scripts in examples/)
launchSiteGeometry.ipynb    lecture notes with every figure and number reproduced by lsg
.github/workflows/
  tests.yml                 runs the tests on GitHub Actions
CHANGELOG.md
LICENSE
README.md
```

The library has three layers. A function calls the layers above its own and, within its layer, other functions of that layer (`groundTrack` calls `inclination`, `animateAzimuth` calls `plotGlobe`); nothing calls a layer below it.

```
data (JSON) -> lsg.loadSites
kernels     topocentricFrame, inclination, launchAzimuth, siteInPlane, rotationGain,
            groundTrack, planeChangeDv, siderealTime
            pure functions of numbers; all the physics is here
products    inclinationRange, launchWindows
            compose the kernels for named sites
plotting    plotGlobe, plotAzimuthCurves, plotReachMap, plotRotationGain,
            plotRangeSafety, plotLaunchWindows, plotPlaneChange, animateAzimuth,
            animateNormal
            draw the products in one style (LaTeX text, one palette);
            change no global graphics default
```

## Functions

| Function | Inputs | Output |
|---|---|---|
| `lsg.loadSites(src)` | file name, path or struct (default: `launch_sites.json`) | `sys`: Earth constants, table of sites |
| `lsg.topocentricFrame(lat, lon)` | numbers or arrays | `[E, N, U]`, 3 × n |
| `lsg.inclination(lat, az)` | numbers or arrays | `inc` |
| `lsg.launchAzimuth(lat, inc)` | numbers or arrays | `[azAsc, azDesc, feasible]` |
| `lsg.siteInPlane(lat, az)` | numbers or arrays | `[u, lamU]` |
| `lsg.rotationGain(lat, az, v, vEq)` | numbers or arrays | `[gain, azRel, vRel]` |
| `lsg.groundTrack(lat0, lon0, az, t, n, omega)` | site, azimuth, times, mean motion, rotation rate | `[lat, lon]` |
| `lsg.planeChangeDv(v1, v2, dInc)` | numbers or arrays | `dv` |
| `lsg.siderealTime(t)` | `datetime` (UTC) | `theta` |
| `lsg.inclinationRange(sys, names)` | sites | table: `lat, incMin, incMax, incMinSafe, incMaxSafe` |
| `lsg.launchWindows(sys, site, inc, raan, day)` | one site, one orbit plane, one UTC day | table: `time, pass, azimuth` |
| `lsg.plotGlobe(sys, site, az, Axes=, View=)` | one site, one or more azimuths | axes |
| `lsg.plotAzimuthCurves(sys, names, Axes=)` | sites | axes |
| `lsg.plotReachMap(sys, names, Axes=)` | sites | axes |
| `lsg.plotRotationGain(sys, names, Altitude=, Parent=)` | sites | three axes |
| `lsg.plotRangeSafety(sys, names, Altitude=, Axes=)` | sites | axes |
| `lsg.plotLaunchWindows(sys, site, inc, raan, day, Sites=, Parent=)` | as `launchWindows` | two axes |
| `lsg.plotPlaneChange(sys, names, Altitude=, Axes=)` | sites | axes |
| `lsg.animateAzimuth(sys, site, file, Azimuths=, View=, Size=, DelayTime=)` | one site, a GIF file | file name |
| `lsg.animateNormal(sys, site, file, Azimuths=, View=, Size=, DelayTime=)` | one site, a GIF file | file name |

`sys` can always be a loaded system, a file name or a struct. Sites are named as in the data file (`sys.sites.Properties.RowNames`).

## Data

`data/launch_sites.json` holds the Earth constants and 22 launch sites, all from Vallado (2013):

```
sys.earth.mu        398600.4418 km^3/s^2   gravitational parameter
sys.earth.radius    6378.137 km            equatorial radius
sys.earth.omega     7.292115e-5 rad/s      rotation rate
sys.sites           table, one row per site: lat, lon, azMin, azMax [rad], note
```

The sites and their range-safety sectors come from Vallado (2013), Table 6-2. A sector runs clockwise from `azMin` to `azMax`. It limits the Earth-fixed azimuth, the direction flown over the ground; as Vallado does to compute the inclination limits of his table, the library applies it to the inertial azimuth, which differs by a few degrees. The inclination limits printed in that table are not stored: `lsg.inclinationRange` computes them from the latitude and the sector, and for three sites (San Marco, Sriharikota, Xichang) the printed limits do not follow from the printed sectors. The signs of Alcantara's latitude and Hammaguira's longitude are corrected (the table prints them as North and East), and Kwajalein's minimum azimuth, printed as −15°, is stored as 345°; the file's notes record each change.

A custom file or struct with the same fields can be passed to `lsg.loadSites`.

`data/coastlines.json` holds the coastlines drawn on the maps and globes: Natural Earth's 1:110m coastline, public domain, in degrees rounded to 0.01°.

## Conventions

- Angles in radians in every function; the figures show degrees.
- Latitude positive North, longitude positive East.
- Azimuth measured from North toward East, in [0, 2π). The launch azimuth is that of the inertial velocity at injection; `lsg.rotationGain` gives the corresponding Earth-fixed azimuth.
- Distances in km, speeds in km/s, times in s, unless a help header says otherwise.
- Inclination in [0, π]: prograde orbits below π/2, retrograde above.

## Theory

With φ the site latitude, Az the launch azimuth, i the inclination, u the argument of latitude of the site, and λ_u its angle along the equator from the ascending node:

| | Equation | Function |
|---|---|---|
| (R) | cos i = cos φ sin Az | `inclination` |
| (B) | \|φ\| ≤ i ≤ 180° − \|φ\| | `inclinationRange` |
| (I) | Az_asc = asin(cos i / cos φ) mod 360°, Az_desc = 180° − Az_asc | `launchAzimuth` |
| (N) | u = atan2(sin φ, cos φ cos Az), λ_u = atan2(sin φ sin Az, cos Az) | `siteInPlane` |
| (W) | window when θ_G(t) = Ω + λ_u − λ (mod 360°) | `launchWindows` |
| (E) | gain ≈ v_eq cos i − (v_eq² / 2v)(cos² φ − cos² i) | `rotationGain` (exact form) |
| (P) | Δv = √((v₂ − v₁)² + 4 v₁ v₂ sin²(Δi/2)) | `planeChangeDv` |

(R) holds for any flight-path angle: a radial velocity does not change the orbit plane. It is Clairaut's relation for the great circle of the orbit, so the orbit never flies farther from the equator than min(i, 180° − i), which gives (B). The notebook derives every equation and discusses each figure.

## Tests

From the repository folder, with plotAngleArc3d on the path:

```matlab
results = runtests("tests")
```

34 tests pass in MATLAB R2023a; a GitHub Actions workflow runs them on R2022a and the latest release at every push to `main` and on every pull request. Without plotAngleArc3d, the five tests that need it (the globe with one azimuth, and the animations) are skipped, marked incomplete, and the other 29 pass.

| File | What is checked |
|---|---|
| `testKernels.m` | (R) against the angular momentum of the injection state; the inclination is constant along the ground track; the symmetries and bounds of (R); (I) inverts (R) and its limits; (N) against the orbit elements of the injection state; the rotation gain and the Earth-fixed azimuth against velocity vectors; the ground track against the rotated orbit; (P) against velocity vectors; the frame and the data loader |
| `testProducts.m` | the reachable inclinations against dense sampling of the sector, for every sector shape; sidereal time against Vallado (2013), Example 3-5; at each window the site lies in the orbit plane; a single window at the vertex, none beyond it |
| `testPlots.m` | no legend or label covers a curve, marker or reference line; every text is LaTeX, whatever the session's defaults, and no global graphics default changes; the globe marks one point per great circle, farthest from the equator, draws its markers in front of the whole globe, its traces translucent with arrowheads, its color scale over the site's inclinations, its angles and dotted radii from the center, hides far-side coastlines and looks along the line of nodes; the map segments, ground tracks, plane-change curves and window dots equal the kernels; the animations write their frames at the size asked |

Published examples are reproduced in the tests, Vallado (2013), Example 3-5 (sidereal time), and in the notebook: Curtis (2005), Example 6.10 (launch azimuths), and Vallado (2013), Examples 6-4 and 6-7 (plane changes). The library was also checked against Curtis (2005), Problem 6.30, and the inclinations printed in Vallado (2013), Table 6-2; those checks are not part of this repository.

## Figures

[examples/exportReadmeImages.m](examples/exportReadmeImages.m) draws the images of this README, and [examples/exportCover.m](examples/exportCover.m) its cover, in portrait and in the landscape layout of the repository's social preview. All figures are in the notebook.

**Orbit planes through a site.** Kourou (left) and Baikonur (right), azimuths every 15°: half a revolution of each trace, colored by inclination over the site's interval |φ| ≤ i ≤ 180° − |φ|, with an arrowhead in the direction of motion. The traces at Az and Az + 180° make one great circle; its triangle marks its northernmost point, on the northbound trace, and is shared by the southbound one. Every triangle lies on or north of the site's parallel: no orbit through the site has i < |φ|.

![Two globes, Kourou and Baikonur, with the traces of orbit planes through each site for azimuths every 15 degrees, colored by inclination, and triangles at the northernmost point of each great circle](images/globes_kourou_baikonur.png)

**Which site reaches which orbit.** Site latitude against inclination: a direct launch reaches the light-green wedge. Each site is a vertical segment, thick within its range-safety sector; the gray lines are constant launch azimuth.

![Map of site latitude against inclination, with the reachable wedge, lines of constant azimuth, six launch sites and reference orbits](images/reach_map.png)

**Range safety.** A site launches only in the azimuths whose ascent crosses the sea or empty land, where spent stages and debris fall harmlessly. The sectors of Cape Canaveral (east, over the Atlantic) and Vandenberg (south, over the Pacific), and the ground track of the first revolution at 200 km for each end of each sector. Cape Canaveral reaches up to 62.3°; Vandenberg starts at 67.3° and reaches polar and sun-synchronous orbits.

![World map with the range-safety sectors of Cape Canaveral and Vandenberg and the first-revolution ground tracks at the ends of each sector](images/range_safety.png)

**Launch windows.** (a) The Earth's rotation carries Baikonur through an orbit plane of inclination 51.6° twice a day, once per pass: the two windows. (b) The time between the two windows depends only on the site latitude and the inclination.

![Launch windows from Baikonur: the right ascension of the site against time of day, and the time between windows against site latitude](images/launch_windows_baikonur.png)

## References

- **Vallado (2013).** D. A. Vallado, *Fundamentals of Astrodynamics and Applications*, 4th ed., Microcosm Press, 2013. Eq. (3-47), p. 188 (sidereal time); pp. 337–344 (launch geometry, launch windows, Table 6-2, plane changes); Example 3-5 (sidereal time); Examples 6-4 and 6-7 (plane changes); the data file.
- **Curtis (2005).** H. D. Curtis, *Orbital Mechanics for Engineering Students*, Elsevier, 2005. Eq. (6.21) (plane change); Sec. 6.9 (launch azimuth and inclination, plane change at apoapsis, Example 6.10); Example 4.7 (sun-synchronous orbit); Problem 6.30.
- **Wakker (2015).** K. F. Wakker, *Fundamentals of Astrodynamics*, TU Delft Library, 2015. Ch. 16 (launch geometry at the injection point, ground track).
- **Larson & Wertz (1999).** W. J. Larson, J. R. Wertz (eds.), *Space Mission Analysis and Design*, 3rd ed., Microcosm, 1999. Sec. 6.4 (launch windows, Earth-fixed azimuth); Fig. 6-5 (Molniya orbit).
- **Battin (1999).** R. H. Battin, *An Introduction to the Mathematics and Methods of Astrodynamics*, rev. ed., AIAA, 1999. Sec. 11.5.
- **Bate, Mueller & White (1971).** R. R. Bate, D. D. Mueller, J. E. White, *Fundamentals of Astrodynamics*, Dover, 1971. Sec. 2.15.
- **Prussing & Conway (1993).** J. E. Prussing, B. A. Conway, *Orbital Mechanics*, Oxford University Press, 1993. Sec. 6.6 (plane change).
- **Tortora & Palli (2019).** P. Tortora, A. Palli, *Dispense di Fondamenti di Meccanica Orbitale*, Università di Bologna, 2019. Secs. 3.7–3.8.
- **Natural Earth.** 1:110m physical vectors, coastline, https://www.naturalearthdata.com/ (public domain; accessed 2026-12-13). The coastlines of the figures.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
