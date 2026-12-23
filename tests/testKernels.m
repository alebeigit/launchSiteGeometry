function tests = testKernels
%TESTKERNELS Identities and unit tests of the kernels and the loader.
%
%   results = runtests("tests")      % from the launchSiteGeometry folder
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
addpath(fileparts(fileparts(mfilename("fullpath"))));
% Grid shared by the tests: latitudes in both hemispheres (equator and
% 80 deg included), azimuths all round the compass. The azimuths avoid the
% exact multiples of 90 deg, where an orbit can be equatorial (no node).
[lat, az] = ndgrid(deg2rad([-80 -45.9 -5 0 5.2 28.5 62.9 80]), deg2rad(2.5:5:357.5));
testCase.TestData.lat = lat(:).';
testCase.TestData.az  = az(:).';
testCase.TestData.ra  = 1.234;      % right ascension of the site at launch [rad]
end

% ------------------------------------------------------------- helpers ----

function [r, v] = stateAtSite(lat, ra, az, gam)
% Unit position and unit velocity at a site, inertial frame: velocity of
% azimuth az and flight-path angle gam.
[E, N, U] = lsg.topocentricFrame(lat, ra + zeros(size(lat)));
r = U;
v = cos(gam) .* (sin(az) .* E + cos(az) .* N) + sin(gam) .* U;
end

function [inc, raan, u] = planeFromState(r, v)
% Inclination, node and argument of latitude from position and velocity.
h    = cross(r, v);
hHat = h ./ vecnorm(h);
n    = cross(repmat([0; 0; 1], 1, size(h, 2)), hHat);      % node line
nHat = n ./ vecnorm(n);
inc  = acos(hHat(3, :));
raan = atan2(nHat(2, :), nHat(1, :));
m    = cross(hHat, nHat);                  % in plane, 90 deg past the node
u    = atan2(dot(r, m), dot(r, nHat));
end

function d = angleDiff(a, b)
d = angle(exp(1i * (a - b)));              % a - b wrapped to (-pi, pi]
end

% ------------------------------------------------- inclination --------

function testInclinationMatchesAngularMomentum(testCase)
% First principles: inc is the angle between h = r x v and the polar axis,
% for any flight-path angle (the radial velocity adds nothing to h).
d = testCase.TestData;
for gam = deg2rad([-30 0 20])
    [r, v] = stateAtSite(d.lat, d.ra, d.az, gam);
    verifyEqual(testCase, lsg.inclination(d.lat, d.az), planeFromState(r, v), AbsTol=1e-12);
end
end

function testInclinationIsInvariantAlongGroundTrack(testCase)
% Clairaut's relation: cos(lat)*sin(az) is the same at every point of the
% orbit (non-rotating Earth). At the vertex of the track (argument of
% latitude pi/2) the motion is due East or West and the latitude is
% min(inc, pi - inc), the highest the orbit reaches.
d = testCase.TestData;
inc = lsg.inclination(d.lat, d.az);
[r0, t0] = stateAtSite(d.lat, d.ra, d.az, 0);
[~, ~, u0] = planeFromState(r0, t0);
for theta = linspace(0, 2*pi, 73)
    [lat, az] = trackPoint(r0, t0, theta);
    verifyEqual(testCase, lsg.inclination(lat, az), inc, AbsTol=1e-9);
end
[lat, az] = trackPoint(r0, t0, pi/2 - u0);          % the vertex of each track
verifyEqual(testCase, lsg.inclination(lat, az), inc, AbsTol=1e-9);
verifyEqual(testCase, lat, min(inc, pi - inc), AbsTol=1e-7);
verifyEqual(testCase, abs(sin(az)), ones(size(az)), AbsTol=1e-12);
end

function [lat, az] = trackPoint(r0, t0, theta)
% Latitude and azimuth after moving an angle theta along the great circle.
r = cos(theta) .* r0 + sin(theta) .* t0;
t = -sin(theta) .* r0 + cos(theta) .* t0;           % direction of motion
lat = asin(r(3, :));
[E, N] = lsg.topocentricFrame(lat, atan2(r(2, :), r(1, :)));
az  = atan2(dot(t, E), dot(t, N));
end

function testInclinationSymmetriesAndBounds(testCase)
d = testCase.TestData;
inc = lsg.inclination(d.lat, d.az);
verifyEqual(testCase, lsg.inclination(d.lat, pi - d.az), inc, "AbsTol", 1e-12, ...
    "az and pi - az (ascending and descending pass) give the same orbit inclination.");
verifyEqual(testCase, lsg.inclination(d.lat, -d.az), pi - inc, "AbsTol", 1e-12, ...
    "Mirroring the azimuth about North turns prograde into retrograde.");
verifyEqual(testCase, lsg.inclination(-d.lat, d.az), inc, "AbsTol", 1e-12, ...
    "Sites at +lat and -lat give the same inclination.");
verifyTrue(testCase, all(inc >= abs(d.lat) - 1e-12 & inc <= pi - abs(d.lat) + 1e-12));
verifyEqual(testCase, lsg.inclination(d.lat, pi/2), abs(d.lat), "AbsTol", 1e-12, ...
    "A due-East launch gives the minimum inclination, |lat|.");
end

% ---------------------------------------------- launch azimuth --------

function testLaunchAzimuthInvertsInclination(testCase)
d = testCase.TestData;
inc = lsg.inclination(d.lat, d.az);
[azAsc, azDesc] = lsg.launchAzimuth(d.lat, inc);

verifyEqual(testCase, lsg.inclination(d.lat, azAsc),  inc, AbsTol=1e-9);
verifyEqual(testCase, lsg.inclination(d.lat, azDesc), inc, AbsTol=1e-9);
verifyTrue(testCase, all(cos(azAsc) >= -1e-12 & cos(azDesc) <= 1e-12), ...
    "azAsc must point North of East-West, azDesc South of it.");
% The original azimuth is one of the two: the one of its own pass.
original = azAsc;
original(cos(d.az) < 0) = azDesc(cos(d.az) < 0);
verifyEqual(testCase, angleDiff(original, d.az), zeros(size(d.az)), AbsTol=1e-9);
end

function testLaunchAzimuthLimits(testCase)
for lat = deg2rad([28.5 -28.5])
    % Boundaries: one azimuth, due East (prograde) or due West (retrograde).
    [a, b] = lsg.launchAzimuth(lat, abs(lat));
    verifyEqual(testCase, [a b], [pi/2 pi/2], AbsTol=1e-6);
    [a, b] = lsg.launchAzimuth(lat, pi - abs(lat));
    verifyEqual(testCase, [a b], [3*pi/2 3*pi/2], AbsTol=1e-6);
    % Outside the boundaries: no azimuth.
    [a, b] = lsg.launchAzimuth(lat, [abs(lat) - 1e-6, pi - abs(lat) + 1e-6, 0]);
    verifyTrue(testCase, all(isnan([a b])));
end
verifyError(testCase, @() lsg.launchAzimuth(pi/2, 1), "lsg:launchAzimuth:pole");
% An unknown latitude gives no azimuth, not the pole error.
[a, b] = lsg.launchAzimuth(NaN, 1);
verifyTrue(testCase, isnan(a) && isnan(b));
end

function testLaunchAzimuthSafe(testCase)
% Azimuths 45 and 135 deg, in turn inside and outside the safety sectors:
% both, one, none; a safety sector through North; the full circle; no safety
% sector.
lat = deg2rad(28.5);
inc = lsg.inclination(lat, pi/4);
azMin = deg2rad([40  40  90 200 350   0 NaN]);
azMax = deg2rad([140 90 140 300  50 360 NaN]);
[~, ~, sa, sd] = lsg.launchAzimuth(lat, inc, azMin, azMax);
verifyEqual(testCase, sa, logical([1 1 0 0 1 1 0]));
verifyEqual(testCase, sd, logical([1 0 1 0 0 1 0]));

% An inclination the site never reaches: no azimuth, hence none allowed.
[~, ~, sa, sd] = lsg.launchAzimuth(lat, deg2rad([10 170]), 0, 2*pi);
verifyFalse(testCase, any([sa sd]));

% Every site of the data file: the limits of lsg.inclinationRange are
% reached inside the safety sector (ends included), and none beyond them.
sys = lsg.loadSites();
r = lsg.inclinationRange(sys);
listed = ~isnan(r.incMinSafe);
safe = @(inc) anySafe(r.lat, inc, sys.sites.azMin, sys.sites.azMax);
verifyEqual(testCase, safe(r.incMinSafe), listed);
verifyEqual(testCase, safe(r.incMaxSafe), listed);
verifyFalse(testCase, any(safe(r.incMinSafe - 1e-3) | safe(r.incMaxSafe + 1e-3)));

% The safety sector is needed when the two flags are asked for.
verifyError(testCase, @() anySafe(lat, inc), "MATLAB:minrhs");
end

function tf = anySafe(varargin)
[~, ~, sa, sd] = lsg.launchAzimuth(varargin{:});
tf = sa | sd;
end

% ------------------------------------------------ site in plane --------

function testSiteInPlaneMatchesOrbitElements(testCase)
% u and the node from the state vectors; independent of the flight-path
% angle, as are inclination and node.
d = testCase.TestData;
[u, raU] = lsg.siteInPlane(d.lat, d.az);
for gam = deg2rad([0 20])
    [r, v] = stateAtSite(d.lat, d.ra, d.az, gam);
    [~, raan, uRef] = planeFromState(r, v);
    verifyEqual(testCase, angleDiff(u, uRef), zeros(size(u)), AbsTol=1e-10);
    verifyEqual(testCase, angleDiff(d.ra - raU, raan), zeros(size(u)), AbsTol=1e-10);
end
% Vallado (2013), Eq. (6-13): sin(lat) = sin(inc)*sin(u).
verifyEqual(testCase, sin(lsg.inclination(d.lat, d.az)) .* sin(u), sin(d.lat), AbsTol=1e-12);
end

function testSiteInPlaneEquatorialIsNaN(testCase)
[u, raU] = lsg.siteInPlane([0 0], [pi/2 3*pi/2]);
verifyTrue(testCase, all(isnan([u raU])));
end

% ------------------------------------------- Earth's rotation --------

function testRotationGainMatchesVectors(testCase)
% First principles: subtract omega x r from the inertial velocity.
d = testCase.TestData;
v = 7.8;  vEq = 0.4651;                         % km/s
[gain, azRel, vRel] = lsg.rotationGain(d.lat, d.az, v, vEq);

[E, N, U] = lsg.topocentricFrame(d.lat, d.ra + zeros(size(d.lat)));
vIn   = v * (sin(d.az) .* E + cos(d.az) .* N);
vSite = cross(repmat([0; 0; vEq], 1, numel(d.lat)), U);   % omega x r, r = R*U
dv    = vIn - vSite;
verifyEqual(testCase, vRel, vecnorm(dv), AbsTol=1e-12);
verifyEqual(testCase, angleDiff(azRel, atan2(dot(dv, E), dot(dv, N))), zeros(size(azRel)), AbsTol=1e-12);
verifyEqual(testCase, gain, v - vRel, AbsTol=1e-15);

% Closed form, and the linear term vEq*cos(inc) with its second-order
% error -vEq^2*cos(lat)^2*cos(az)^2/(2v): the remainder is third order.
inc = lsg.inclination(d.lat, d.az);
verifyEqual(testCase, vRel.^2, v^2 - 2*v*vEq*cos(inc) + vEq^2*cos(d.lat).^2, AbsTol=1e-10);
second = -vEq^2 * cos(d.lat).^2 .* cos(d.az).^2 / (2*v);
verifyLessThanOrEqual(testCase, abs(gain - vEq*cos(inc) - second), vEq^3/v^2);

% Due East and due West the linear term is exact: gain = +-vEq*cos(lat).
verifyEqual(testCase, lsg.rotationGain(d.lat, pi/2, v, vEq), vEq*cos(d.lat), AbsTol=1e-14);
verifyEqual(testCase, lsg.rotationGain(d.lat, 3*pi/2, v, vEq), -vEq*cos(d.lat), AbsTol=1e-14);
end

function testRotationGainAzimuthCorrection(testCase)
% Larson & Wertz (1999), Eq. (6-42c): tan(gamma) = vEq*cos(lat)*cos(az) /
% (v - vEq*cos(inc)). The vectors of the test above fix the sign:
% azRel = az - gamma for every pass.
d = testCase.TestData;
v = 7.8;  vEq = 0.4651;
[~, azRel] = lsg.rotationGain(d.lat, d.az, v, vEq);
gam = atan(vEq * cos(d.lat) .* cos(d.az) ./ (v - vEq * cos(lsg.inclination(d.lat, d.az))));
verifyEqual(testCase, angleDiff(azRel, d.az - gam), zeros(size(gam)), AbsTol=1e-12);

% A polar orbit launched northbound must be flown slightly West of North
% to cancel the site's eastward velocity; due East is flown due East.
[~, azPolar] = lsg.rotationGain(deg2rad(28.5), 0, v, vEq);
verifyTrue(testCase, azPolar > 3*pi/2 && azPolar < 2*pi);
[~, azEast] = lsg.rotationGain(deg2rad(28.5), pi/2, v, vEq);
verifyEqual(testCase, azEast, pi/2, AbsTol=1e-12);
end

% ----------------------------------------------------- ground track ----

function testGroundTrackMatchesRotatedOrbit(testCase)
% Circular motion in the inertial frame, r(t) = cos(nt) r0 + sin(nt) v0,
% seen from an Earth turned by omega*t (Greenwich on the site's meridian
% at t = 0). Equatorial orbits from the equator (no node) included.
d = testCase.TestData;
[lat, az] = deal([d.lat 0 0], [d.az pi/2 3*pi/2]);
[n, omega] = deal(1.17e-3, 7.292115e-5);
for t = [0 700 2600 5400]
    [r0, v0] = stateAtSite(lat, 0, az, 0);
    r = cos(n*t) .* r0 + sin(n*t) .* v0;
    lonRef = atan2(r(2, :), r(1, :)) - omega*t;
    [la, lo] = lsg.groundTrack(lat, 0, az, t, n, omega);
    verifyEqual(testCase, la, asin(r(3, :)), "AbsTol", 1e-12, sprintf("t = %g s", t));
    verifyEqual(testCase, angleDiff(lo, lonRef), zeros(size(lo)), "AbsTol", 1e-12, sprintf("t = %g s", t));
    verifyTrue(testCase, all(lo >= -pi & lo < pi));
end
end

% ----------------------------------------------- plane change --------

function testPlaneChangeDvMatchesVectors(testCase)
[v1, v2, dInc] = ndgrid([1.6 3.07 7.8], [1.6 3.07 7.8], deg2rad([0 1e-7 5 28.5 51.6 90 180]));
dv = lsg.planeChangeDv(v1, v2, dInc);
verifyEqual(testCase, dv, sqrt((v2.*cos(dInc) - v1).^2 + (v2.*sin(dInc)).^2), AbsTol=1e-12);
same = v1 == v2;
verifyEqual(testCase, dv(same), 2 * v1(same) .* sin(dInc(same)/2), "RelTol", 1e-12, ...
    "Equal speeds: pure plane change, Prussing & Conway (1993), Eq. (6.24).");
end

% --------------------------------------------------- frame and data ----

function testTopocentricFrame(testCase)
d = testCase.TestData;
[E, N, U] = lsg.topocentricFrame(d.lat, d.ra + zeros(size(d.lat)));
verifyEqual(testCase, [vecnorm(E); vecnorm(N); vecnorm(U)], ones(3, numel(d.lat)), AbsTol=1e-12);
verifyEqual(testCase, [dot(E, N); dot(N, U); dot(U, E)], zeros(3, numel(d.lat)), AbsTol=1e-12);
verifyEqual(testCase, cross(E, N), U, AbsTol=1e-12);
% Tortora & Palli (2019), Eq. (232): the polar axis is (0, cos(lat), sin(lat)).
z = [0; 0; 1];
verifyEqual(testCase, [z.' * E; z.' * N; z.' * U], [zeros(size(d.lat)); cos(d.lat); sin(d.lat)], AbsTol=1e-12);
% A scalar latitude or longitude is used at every point.
[lat, lon] = deal(0.3, [0 1 2]);
[E1, N1, U1] = lsg.topocentricFrame(lat, lon);
[E2, N2, U2] = lsg.topocentricFrame(lat + zeros(size(lon)), lon);
verifyEqual(testCase, {E1, N1, U1}, {E2, N2, U2});
[E1, N1, U1] = lsg.topocentricFrame(lon, lat);
[E2, N2, U2] = lsg.topocentricFrame(lon, lat + zeros(size(lon)));
verifyEqual(testCase, {E1, N1, U1}, {E2, N2, U2});
end

function testLoadSites(testCase)
sys = lsg.loadSites();
verifyEqual(testCase, height(sys.sites), 22);
verifyEqual(testCase, sys.sites{"Kourou", ["lat" "lon" "azMin" "azMax"]}, ...
    deg2rad([5.235 -52.772 351 95]), AbsTol=1e-15);
% Vallado (2013) prints +2.283 for Alcantara, which lies south of the equator.
verifyEqual(testCase, sys.sites{"Alcantara", "lat"}, deg2rad(-2.283), AbsTol=1e-15);
% Vallado (2013) prints +3.066 for Hammaguira, which lies west of Greenwich, and
% -15 for the minimum azimuth of Kwajalein.
verifyEqual(testCase, sys.sites{"Hammaguira", "lon"}, deg2rad(-3.066), AbsTol=1e-15);
verifyEqual(testCase, sys.sites{"Kwajalein", "azMin"}, deg2rad(345), AbsTol=1e-15);
verifyTrue(testCase, all(isnan(sys.sites{"Yavne", ["azMin" "azMax"]})), ...
    "A site without azimuth limits gets NaN.");
% Vallado (2013), Eq. (6-15): speed of the equator 465.101 m/s.
verifyEqual(testCase, sys.earth.omega * sys.earth.radius, 0.46510114, AbsTol=1e-6);

% A struct with the same fields, angles in degrees.
s.name  = "Test";
s.earth = sys.earth;
s.sites = struct("name", {"A", "B"}, "lat", {10, -20}, "lon", {0, 30}, ...
    "azMin", {45, 90}, "azMax", {135, 180});
t = lsg.loadSites(s);
verifyEqual(testCase, t.sites{"B", "lat"}, deg2rad(-20), AbsTol=1e-15);
verifyEqual(testCase, lsg.loadSites(t), t, "Loading the output again must convert nothing.");

s.sites = rmfield(s.sites, "azMax");
verifyError(testCase, @() lsg.loadSites(s), "lsg:loadSites:missingField");
end

function testLoadSitesFiles(testCase)
% A bundled file by name, with or without .json; a clear error for a
% file that does not exist.
verifyEqual(testCase, lsg.loadSites("launch_sites.json"), lsg.loadSites());
verifyError(testCase, @() lsg.loadSites("no_such_sites"), "lsg:loadSites:file");

% A file whose sites have different fields: optional text and the safety
% sector may be given for some sites only, in any order.
file = tempname + ".json";
addTeardown(testCase, @delete, file);
writelines("{""earth"": {""mu"": 398600, ""radius"": 6378, ""omega"": 7.29e-5}, ""sites"": [" + ...
    "{""name"": ""A"", ""lat"": 10, ""lon"": 0, ""note"": ""text"", ""azMin"": 45, ""azMax"": 135}," + ...
    "{""lon"": 30, ""name"": ""B"", ""lat"": -20}]}", file);
sys = lsg.loadSites(file);
verifyEqual(testCase, sys.sites{:, ["lat" "lon" "azMin" "azMax"]}, ...
    deg2rad([10 0 45 135; -20 30 NaN NaN]), AbsTol=1e-15);
verifyEqual(testCase, string(sys.sites.note), ["text"; ""]);
end

function testLoadSitesHalfSector(testCase)
% A safety sector with one end only is an error, not a wrong interval.
s.earth = lsg.loadSites().earth;
s.sites = struct("name", "A", "lat", 10, "lon", 0, "azMin", 45, "azMax", NaN);
verifyError(testCase, @() lsg.loadSites(s), "lsg:loadSites:sector");
end

function testAsymptoteAzimuth(testCase)
% Flying the returned arc from the site at the returned azimuth ends at the
% asymptote, the short way and the long way; the inclination (4) reaches
% its declination.
[lat, dec, ra] = ndgrid(deg2rad([-60 -28 0 28 60]), deg2rad([-70 -28 0 10 45]), deg2rad(-170:35:180));
[lat, dec, ra] = deal(lat(:).', dec(:).', ra(:).');
[az, arc] = lsg.asymptoteAzimuth(lat, dec, ra);
[E, N, U] = lsg.topocentricFrame(lat, ra);         % right ascensions from the asymptote
S = [cos(dec); zeros(size(dec)); sin(dec)];
for way = [0 1]
    a = az + pi * way;
    b = arc + 2 * way * (pi - arc);
    verifyEqual(testCase, cos(b) .* U + sin(b) .* (sin(a) .* E + cos(a) .* N), S, AbsTol=1e-12);
    inc = lsg.inclination(lat, a);
    verifyGreaterThanOrEqual(testCase, min(inc, pi - inc), abs(dec) - 1e-7);
end
end
