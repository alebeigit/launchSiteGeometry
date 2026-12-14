# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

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
