function tests = testProducts
%TESTPRODUCTS Inclination ranges, sidereal time and launch windows.
%
%   results = runtests("tests")      % from the launchSiteGeometry folder
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
addpath(fileparts(fileparts(mfilename("fullpath"))));
testCase.TestData.sys = lsg.loadSites();
end

function sys = customSites(lat, azMin, azMax)
% Sites at the given latitudes and safety sectors (degrees), named "s1",
% "s2", ...
sys.earth = lsg.loadSites().earth;
n = numel(lat);
sys.sites = struct("name", cellstr(compose("s%d", 1:n)), "lat", num2cell(lat), ...
    "lon", num2cell(zeros(1, n)), "azMin", num2cell(azMin), "azMax", num2cell(azMax));
sys = lsg.loadSites(sys);
end

% ------------------------------------------------ inclination range ----

function testInclinationRangeMatchesSampling(testCase)
% Every site of the data file: the limits from the safety sector ends and from
% due East / due West agree with a dense sampling of the safety sector.
sys = testCase.TestData.sys;
r = lsg.inclinationRange(sys);
verifyEqual(testCase, r.incMin, abs(r.lat));
verifyEqual(testCase, r.incMax, pi - abs(r.lat));

for name = string(r.Properties.RowNames).'
    [lat, a, b] = deal(sys.sites{name, "lat"}, sys.sites{name, "azMin"}, sys.sites{name, "azMax"});
    if isnan(a)
        verifyTrue(testCase, isnan(r{name, "incMinSafe"}) && isnan(r{name, "incMaxSafe"}), name);
        continue
    end
    inc = lsg.inclination(lat, a + linspace(0, mod(b - a, 2*pi), 20001));
    verifyEqual(testCase, r{name, ["incMinSafe" "incMaxSafe"]}, [min(inc) max(inc)], ...
        "AbsTol", 1e-6, name);
end
end

function testInclinationRangeSectorShapes(testCase)
% Full circle; safety sector through North; single azimuth; safety sector
% containing both due East and due West (clockwise from 45 to 315 deg).
sys = customSites([30 30 30 -30], [0 350 100 45], [360 45 100 315]);
r = lsg.inclinationRange(sys);
lat = deg2rad(30);
verifyEqual(testCase, r{"s1", ["incMinSafe" "incMaxSafe"]}, [lat pi-lat], AbsTol=1e-12);
verifyEqual(testCase, r{"s2", ["incMinSafe" "incMaxSafe"]}, ...
    lsg.inclination(lat, deg2rad([45 350])), AbsTol=1e-12);
verifyEqual(testCase, r{"s3", ["incMinSafe" "incMaxSafe"]}, ...
    lsg.inclination(lat, deg2rad([100 100])), AbsTol=1e-12);
verifyEqual(testCase, r{"s4", ["incMinSafe" "incMaxSafe"]}, [lat pi-lat], AbsTol=1e-12);
end

% ---------------------------------------------------- sidereal time ----

function testSiderealTimeVallado(testCase)
% Vallado (2013), Example 3-5: 1992 August 20, 12:14 UT1 -> 152.578787810 deg.
t = datetime(1992, 8, 20, 12, 14, 0);
verifyEqual(testCase, rad2deg(lsg.siderealTime(t)), 152.578787810, AbsTol=1e-7);
% The same instant given in another time zone (Rome, summer time: UTC+2).
tRome = datetime(1992, 8, 20, 14, 14, 0, TimeZone="Europe/Rome");
verifyEqual(testCase, lsg.siderealTime(tRome), lsg.siderealTime(t), AbsTol=1e-12);
% One sidereal day later the Earth has turned once with respect to the stars.
verifyEqual(testCase, cos(lsg.siderealTime(t + seconds(86164.0905))), ...
    cos(lsg.siderealTime(t)), AbsTol=1e-6);
end

% --------------------------------------------------- launch windows ----

function testLaunchWindowsPutSiteInPlane(testCase)
% At each window the site is in the target plane, and a launch at the
% returned azimuth has the target's angular momentum direction.
% Tolerance 1e-6 rad: the time is found with the rotation rate omega, as
% in Vallado (2013), Eq. (6-17), which differs from the sidereal-time rate of
% Eq. (3-47) by 1e-7 relative (at most 0.01 s in a day).
sys = testCase.TestData.sys;
day = datetime(2026, 12, 13);
cases = {"Baikonur", 51.6; "Cape Canaveral", 28.6; "Kourou", 5.3; ...
         "Woomera", 51.6; "Vandenberg", 98.43; "Plesetsk", 116};
for k = 1:height(cases)
    [name, inc] = deal(cases{k, 1}, deg2rad(cases{k, 2}));
    [lat, lon] = deal(sys.sites{name, "lat"}, sys.sites{name, "lon"});
    for raan = deg2rad([0 100 250])
        w = lsg.launchWindows(sys, name, inc, raan, day);
        verifyTrue(testCase, ismember(height(w), [2 3]), name);
        verifyTrue(testCase, issorted(w.time) && all(w.time - day < days(1)));
        verifyTrue(testCase, all(w.pass(cos(w.azimuth) > 0) == "ascending"));

        h = [sin(raan)*sin(inc); -cos(raan)*sin(inc); cos(inc)];
        [E, N, U] = lsg.topocentricFrame(lat + zeros(1, height(w)), ...
            lsg.siderealTime(w.time).' + lon);
        v = sin(w.azimuth.') .* E + cos(w.azimuth.') .* N;
        verifyEqual(testCase, h.' * U, zeros(1, height(w)), "AbsTol", 1e-6, name);
        verifyEqual(testCase, cross(U, v), repmat(h, 1, height(w)), "AbsTol", 1e-6, name);
    end
end
end

function testLaunchWindowsSpacing(testCase)
% Time between the windows, Eq. (24) of the notes: (180 deg - 2*lamAsc)/omega
% from the ascending to the descending one, sin(lamAsc) = tan(lat)/tan(inc).
% It is the shorter interval for a prograde orbit from the North or a
% retrograde one from the South; otherwise the descending window opens it.
sys = customSites([46 -46 46 -46 0 46], zeros(1, 6), 360 * ones(1, 6));
inc = deg2rad([51.6 51.6 128.4 128.4 51.6 90]);
day = datetime(2026, 12, 13);
turn = 2*pi / sys.earth.omega;
for k = 1:numel(inc)
    w = lsg.launchWindows(sys, "s" + k, inc(k), 1, day);
    gap = mod(seconds(w.time(find(w.pass == "descending", 1)) - w.time(find(w.pass == "ascending", 1))), turn);
    lamAsc = asin(tan(sys.sites{"s" + k, "lat"}) / tan(inc(k)));
    verifyEqual(testCase, gap, (pi - 2*lamAsc) / sys.earth.omega, AbsTol=1e-3);
    if k <= 4
        verifyEqual(testCase, gap < turn / 2, ismember(k, [1 4]));
    end
end
end

function testLaunchWindowsSafe(testCase)
% The pass inside the safety sector: from Baikonur (340 to 90 deg) into 51.6
% deg the ascending one, 63.4 deg; from Vandenberg (152 to 202 deg) into 98.43
% deg the descending one; from Yavne, without a listed safety sector, neither.
sys = testCase.TestData.sys;
day = datetime(2026, 12, 13);
cases = {"Baikonur", 51.6, "ascending"; "Vandenberg", 98.43, "descending"; "Yavne", 51.6, "none"};
for k = 1:height(cases)
    w = lsg.launchWindows(sys, cases{k, 1}, deg2rad(cases{k, 2}), 1, day);
    verifyEqual(testCase, w.safe, w.pass == cases{k, 3}, cases{k, 1});
end
% Due East, at the end of the safety sector: safe whether East opens or
% closes it.
sys = customSites([30 30 30], [90 340 100], [190 90 190]);
for k = 1:3
    w = lsg.launchWindows(sys, "s" + k, acos(cos(deg2rad(30))), 1, day);
    verifyTrue(testCase, all(w.pass == "vertex") && all(w.safe == (k < 3)));
end
end

function testLaunchWindowsTimeZone(testCase)
% A datetime with a time zone stands for its instant: the windows are
% those of its UTC day, in UTC. Midnight in New York on 8 March 2026 (the
% day clocks go forward) is 05:00 UTC on 8 March; 22:00 is 02:00 UTC on
% 9 March.
sys = testCase.TestData.sys;
inc = deg2rad(51.6);
zoned = datetime(2026, 3, 8, [0 22], 0, 0, TimeZone="America/New_York");
utc   = datetime(2026, 3, [8 9]);
for raan = deg2rad(0:5:355)
    for k = 1:2
        ref = lsg.launchWindows(sys, "Cape Canaveral", inc, raan, utc(k));
        w   = lsg.launchWindows(sys, "Cape Canaveral", inc, raan, zoned(k));
        verifyEqual(testCase, string(w.time.TimeZone), "UTC");
        w.time.TimeZone = "";
        verifyEqual(testCase, w(:, ["pass" "azimuth"]), ref(:, ["pass" "azimuth"]));
        verifyEqual(testCase, seconds(w.time - ref.time), zeros(height(ref), 1), AbsTol=1e-6);
    end
end
end

function testLaunchWindowsVertexAndNone(testCase)
sys = customSites([30 30], [0 0], [360 360]);
day = datetime(2026, 12, 13);
w = lsg.launchWindows(sys, "s1", deg2rad(30), 1, day);          % |lat| = inc
verifyTrue(testCase, ismember(height(w), [1 2]) && all(w.pass == "vertex"));
verifyEqual(testCase, w.azimuth, pi/2 + zeros(height(w), 1), AbsTol=1e-6);

% The same orbit with inc from a round trip (off by round-off from lat).
w2 = lsg.launchWindows(sys, "s1", acos(cos(deg2rad(30))), 1, day);
verifyEqual(testCase, w2.time, w.time, AbsTol=seconds(0.01));
verifyTrue(testCase, all(w2.pass == "vertex"));

w = lsg.launchWindows(sys, "s1", deg2rad(20), 1, day);          % |lat| > inc
verifyEqual(testCase, height(w), 0);

verifyError(testCase, @() lsg.launchWindows(sys, "s1", 0, 1, day), "lsg:launchWindows:equatorial");
verifyError(testCase, @() lsg.launchWindows(sys, "s1", 4, 1, day), "MATLAB:validators:mustBeInRange");
end
