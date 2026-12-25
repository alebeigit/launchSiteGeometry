# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- `lsg.plotAngles`: a schematic of every angle of the ground track and of the launch window on the sphere, Figure 6 of the notes; the later figures move up by one.
- Section 9 of the notes, interplanetary launch windows: the orbit plane through the site and a departure asymptote, the launch azimuth against time, the windows a safety sector leaves, the coast in the parking orbit. After Clarke (1963) and Sergeyevsky, Snyder & Cunniff (1983), with the Dragonfly launch of Ellison, Englander & McQuaide (2023) as example. References move to Section 10. Suggested by Donald Ellison.
- `lsg.asymptoteAzimuth`, `lsg.interplanetaryWindows` and `lsg.plotInterplanetaryWindows`: azimuth toward an asymptote, the windows of one day, and their figure, Figure 11. The asymptote refers to the equinox and the equator of date; the help gives the conversion from J2000.
- `lsg.plotDeparture`: a schematic of the site, the parking orbit, the hyperbola and its asymptote, on the sphere and in the orbit plane, Figure 10.
- `examples/quickStart.m`, the calls of the README's quick start ready to run, and a button in the README that opens it in MATLAB Online.
- New published checks in `tests/testLiterature.m`: Clarke (1963), Sergeyevsky, Snyder & Cunniff (1983), Ellison, Englander & McQuaide (2023), and the launch times and coasts of the JPL trajectory tables of 1965 to Mars and to the Moon.

### Changed

- Section 6 of the notes defines every angle and states its frame: right ascensions, counted from the vernal equinox, are inertial; longitudes, counted from Greenwich, are Earth-fixed. Injection is at the time t₀.
- The right ascension counted from the node is written α_u (`raU` in the code) instead of λ_u: it is not a longitude. The longitude of the launch site is λ₀ everywhere.
- Section 6 of the notes is called "Range safety and ground tracks". Its equations are renumbered: (17) is new, the old (17)–(20) are now (18)–(21), and the old (21) is gone.
- Section 6 of the notes finds the argument of latitude of the launch site, u₀, and drops the separate derivation of α_u(u₀), which follows from u₀.
- The notes are read on GitHub; the links to nbviewer are gone.
- plotAngleArc3d 2.2.0 instead of 2.1.1, in the tests, in `examples/quickStart.m` and in the requirements. The figures do not change.

## [2.1.0] - 2026-12-16

### Changed

- `lsg.plotPlaneChange` draws only the cost of the plane change itself, in the parking orbit and at the apogee of the transfer orbit. The third curve, the extra cost of a burn combined with the circularization, is gone: it was an excess beside two full costs, and made the combined burn look cheaper than the plane change alone.
- Section 8 of the notes compares the combined burn with two separate burns by their totals, and covers every target a site cannot reach directly: below its lowest inclination, above its highest, and those that only its safety sector excludes.
- The notes, the README, the help texts and the legend of `lsg.plotRangeSafety` say "safety sector" wherever they said only "sector".
- `lsg.plotLaunchWindows`, panel (a), draws the trace of the orbit plane and the path of the site as seen from the stars, with the windows where they cross; panel (b) draws both intervals between the windows, ascending to descending and descending to ascending.
- `lsg.plotRangeSafety` marks the direction of flight and the end of each track.
- Sections 6 and 7 of the notes are rewritten: the angles of the site in the orbit plane are derived where the ground track needs them; right ascension, sidereal time and "mod 360°" are defined; the window condition, the time between the windows, their order and their merging are explained.

### Fixed

- The notes define the safety sector $S$ of Eq. (16).
- Eq. (9) of the notes and the README gave a negative descending azimuth for retrograde orbits, where the library returns the right one, between 90° and 270°.

## [2.0.0] - 2026-12-15

### Added

- `lsg.launchAzimuth(lat, inc, azMin, azMax)` tells whether each of the two azimuths lies in the site's range-safety sector: outputs `safeAsc` and `safeDesc`.
- `lsg.launchWindows` gives the same answer for each window, in the new column `safe`.

### Changed

- `lsg.plotRotationGain`, panel (a), draws the exact gain of each site over the inclinations it reaches, with the first-order gain as a dashed reference and an inset that enlarges the curves around 90°; before, it drew the first-order gain only.
- An azimuth within 1e-6 rad of an end of a sector counts as inside it, so that round-off does not exclude a launch at the end itself.
- The notes check the azimuths of Curtis (2005), Example 6.10, and the windows from Baikonur against the sectors.

### Removed

- **Breaking:** the output `feasible` of `lsg.launchAzimuth`. It repeated what the azimuths say: they are NaN where the site never reaches the inclination. Use `~isnan(azAsc)` instead.

## [1.2.0] - 2026-12-15

### Added

- `tests/testLiterature.m`: Curtis (2005), Example 6.10 and Problem 6.30, and Vallado (2013), Table 6-2 and Examples 6-4 and 6-7, reproduced in the tests.
- The notes derive the angle of the site along the equator, Eq. (17), and give the size of the shift that comes from applying the sectors to the inertial azimuth.
- A link to the notebook on nbviewer, where its table of contents works.

### Changed

- The notes and the README present the range-safety sectors as those tabulated by Vallado (2013): 18 of the 22 sites have one, and they are not current range rules.
- Sriharikota is no longer among the sites of the figures: its printed sector contains due South and due West, over land. The data file keeps it, with a note.
- `lsg.plotPlaneChange` places each site at the lowest inclination within its sector, not at its latitude: Vandenberg, whose sector excludes due East, moves from 34.7° to 67.3°.
- `lsg.plotReachMap`, `lsg.plotAzimuthCurves` and `lsg.plotRangeSafety` fit MATLAB's default figure window.
- The site's name in `lsg.plotGlobe` no longer crosses the trace and the Earth's axis for a launch to the North-East.
- The contents on the cover follow the sections of the notes.
- The notebook writes its animations to the temporary folder and leaves the repository's copies alone.
- First-order gain is called so everywhere; GEO, GTO and SSO are defined; one format for every reference and citation.
- The workflow uses a fixed version of plotAngleArc3d, and the tests that need it fail there if it is missing.

### Fixed

- `lsg.loadSites` accepts a bundled file name with its extension and sites with different optional fields, names the file it cannot find, and rejects a sector with one end only, which gave a wrong interval.
- The animations at frame sizes larger than the screen, and `lsg.animateAzimuth` for a sector narrower than 0.5°.
- Site names with characters special to LaTeX, and a site at a pole among the sites of `lsg.plotRotationGain` and `lsg.plotLaunchWindows`.
- The notes said that the curves of inclination against azimuth are flat near due East at every latitude, and that the two windows merge as |φ| approaches i; they flatten only away from the equator, and merge at min(i, 180° − i).

## [1.1.0] - 2026-12-14

### Added

- A cover for the README and the notebook, and its landscape layout for the repository's social preview, drawn by `examples/exportCover.m`.
- `lsg.animateNormal`: the azimuth sweep seen from the side, where the orbit normal turns in the plane perpendicular to the site's radius and the bounds of the inclination appear as angles; in the README and as Animation 2 of the notes.

### Changed

- The azimuth relative to the ground is called the Earth-fixed azimuth, Az_rel, throughout the notes, the README and the help texts.
- The notes, the README and `lsg.inclinationRange` state that the range-safety sectors are applied to the inertial azimuth, as in Vallado (2013), Table 6-2.
- Uniform wording: first-revolution ground tracks, the Earth's rotation, low orbit; the ISS abbreviation defined at its first use.
- The Natural Earth reference gives its access date.
- `lsg.animateAzimuth` keeps white and the flat areas of its frames in their exact colors: one palette for both animations, with the most frequent colors exact and each pixel on its nearest color. Its GIF in the README now shows the translucent globe of Figure 1.
- The notes state what the first-order rotation gain is, the component of the site's velocity along the launch direction.

### Removed

- The reference to Karabeyoglu (2019), lecture slides.

### Fixed

- The notes credited Vallado (2013), Eqs. (6-14)–(6-15), with the azimuth correction; they give the site's velocity, and the correction is from Larson & Wertz (1999), Eq. (6-42c).

## [1.0.0] - 2026-12-13

First public version.

### Added

- `lsg` package: data loader (`loadSites`); kernels `topocentricFrame`, `inclination`, `launchAzimuth`, `siteInPlane`, `rotationGain`, `groundTrack`, `planeChangeDv`, `siderealTime`; products `inclinationRange`, `launchWindows`; plotting `plotGlobe`, `plotAzimuthCurves`, `plotReachMap`, `plotRotationGain`, `plotRangeSafety`, `plotLaunchWindows`, `plotPlaneChange`, and the animation `animateAzimuth`.
- Data: the Earth constants and 22 launch sites with their range-safety sectors, from Vallado (2013), as a JSON file with its sources; the coastlines of the figures from Natural Earth (public domain).
- Notebook `launchSiteGeometry.ipynb`: lecture notes that derive each equation and reproduce each figure and number with `lsg`.
- Figures in one style: LaTeX text and one pastel palette.
- Tests: 33 tests in `tests/` (kernels, products, figures), run by a GitHub Actions workflow on MATLAB R2022a and the latest release.
- Example: the script that makes the README images.

[Unreleased]: https://github.com/alebeigit/launchSiteGeometry/compare/v2.1.0...HEAD
[2.1.0]: https://github.com/alebeigit/launchSiteGeometry/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/alebeigit/launchSiteGeometry/compare/v1.2.0...v2.0.0
[1.2.0]: https://github.com/alebeigit/launchSiteGeometry/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/alebeigit/launchSiteGeometry/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/alebeigit/launchSiteGeometry/releases/tag/v1.0.0
