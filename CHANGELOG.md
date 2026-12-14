# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- A cover for the README and the notebook, and its landscape layout for the repository's social preview, drawn by `examples/exportCover.m`.

## [1.0.0] - 2026-12-13

First public version.

### Added

- `lsg` package: data loader (`loadSites`); kernels `topocentricFrame`, `inclination`, `launchAzimuth`, `siteInPlane`, `rotationGain`, `groundTrack`, `planeChangeDv`, `siderealTime`; products `inclinationRange`, `launchWindows`; plotting `plotGlobe`, `plotAzimuthCurves`, `plotReachMap`, `plotRotationGain`, `plotRangeSafety`, `plotLaunchWindows`, `plotPlaneChange`, and the animation `animateAzimuth`.
- Data: the Earth constants and 22 launch sites with their range-safety sectors, from Vallado (2013), as a JSON file with its sources; the coastlines of the figures from Natural Earth (public domain).
- Notebook `launchSiteGeometry.ipynb`: lecture notes that derive each equation and reproduce each figure and number with `lsg`.
- Figures in one style: LaTeX text and one pastel palette.
- Tests: 33 tests in `tests/` (kernels, products, figures), run by a GitHub Actions workflow on MATLAB R2022a and the latest release.
- Example: the script that makes the README images.
