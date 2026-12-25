function tests = testProducts
%TESTPRODUCTS Inclination ranges, sidereal time, launch and interplanetary windows.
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
% Time between the windows, Eq. (24) of the notes: (180 deg - 2*raAsc)/omega
% from the ascending to the descending one, sin(raAsc) = tan(lat)/tan(inc).
% It is the shorter interval for a prograde orbit from the North or a
% retrograde one from the South; otherwise the descending window opens it.
sys = customSites([46 -46 46 -46 0 46], zeros(1, 6), 360 * ones(1, 6));
inc = deg2rad([51.6 51.6 128.4 128.4 51.6 90]);
day = datetime(2026, 12, 13);
turn = 2*pi / sys.earth.omega;
for k = 1:numel(inc)
    w = lsg.launchWindows(sys, "s" + k, inc(k), 1, day);
    gap = mod(seconds(w.time(find(w.pass == "descending", 1)) - w.time(find(w.pass == "ascending", 1))), turn);
    raAsc = asin(tan(sys.sites{"s" + k, "lat"}) / tan(inc(k)));
    verifyEqual(testCase, gap, (pi - 2*raAsc) / sys.earth.omega, AbsTol=1e-3);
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

% --------------------------------------------- interplanetary windows ----

function testInterplanetaryWindowsContainAsymptote(testCase)
% When a window opens and closes, the plane of a launch at the returned
% azimuth contains the asymptote, and the satellite reaches it after
% the returned arc. Checked with vectors; asymptotes North and South of the
% site's latitude. Tolerance 1e-6 rad, as for the launch windows.
sys = testCase.TestData.sys;
for name = ["Cape Canaveral" "Kourou" "Baikonur" "Vandenberg" "Woomera"]
    [lat, lon] = deal(sys.sites{name, "lat"}, sys.sites{name, "lon"});
    for dec = deg2rad([-40 -10 0 20 40])
        w = lsg.interplanetaryWindows(sys, name, 2, dec, datetime(2027, 6, 20));
        verifyTrue(testCase, issorted(w.open) && all(w.close > w.open));
        verifyEqual(testCase, w.arcOpen < pi, w.way == "short");
        S   = [cos(dec)*cos(2); cos(dec)*sin(2); sin(dec)];
        t   = [w.open; w.close];
        az  = [w.azOpen; w.azClose].';
        arc = [w.arcOpen; w.arcClose].';
        [E, N, U] = lsg.topocentricFrame(lat + 0*az, lsg.siderealTime(t).' + lon);
        v = sin(az) .* E + cos(az) .* N;
        verifyEqual(testCase, cos(arc) .* U + sin(arc) .* v, repmat(S, 1, numel(t)), "AbsTol", 1e-6, name);
    end
end
end

function testInterplanetaryWindowsMatchSampling(testCase)
% The windows are the times when an allowed azimuth points to the
% asymptote: compared with the plane through the site and the asymptote
% every minute, for safety sectors of every shape.
sys = customSites([28.5 28.5 46 -31 0 60 28.5], [32 90 340 350 10 100 100], [111 90.5 90 45 80 290 60]);
day = datetime(2027, 6, 20);
t   = day + minutes(0.5:1440).';
for k = 1:height(sys.sites)
    s = sys.sites("s" + k, :);
    width = mod(s.azMax - s.azMin, 2*pi);
    for dec = deg2rad([-70 -35 -28.5 0 12 28.5 50])
        w = lsg.interplanetaryWindows(sys, "s" + k, 1, dec, day);
        [E, N] = lsg.topocentricFrame(s.lat + zeros(1, numel(t)), lsg.siderealTime(t).' + s.lon);
        S  = [cos(dec)*cos(1); cos(dec)*sin(1); sin(dec)];
        az = atan2(S.' * E, S.' * N).';
        for way = ["short" "long"]
            on = mod(az + pi*(way == "long") - s.azMin, 2*pi) <= width;
            in = false(size(t));
            for j = find(w.way == way).'          % also the same window one sidereal day earlier
                for back = [0 2*pi/sys.earth.omega]
                    in = in | (t >= w.open(j) - seconds(back) & t <= w.close(j) - seconds(back));
                end
            end
            verifyEqual(testCase, in, on, "s" + k + ", " + way + " way, dec " + rad2deg(dec));
        end
    end
end
end

function testInterplanetaryWindowsLimits(testCase)
% One azimuth: an instant on each way. No azimuth reaches the asymptote: no
% window. Every azimuth allowed: open all day. No listed safety sector: an
% error, unless the azimuths are given.
sys = testCase.TestData.sys;
day = datetime(2027, 6, 20);
w = lsg.interplanetaryWindows(sys, "Cape Canaveral", 1, 0.1, day, Azimuths=[pi/2 pi/2]);
verifyEqual(testCase, sort(w.way), ["long"; "short"]);
verifyEqual(testCase, seconds(w.close - w.open), [0; 0], AbsTol=1e-6);
verifyEqual(testCase, [w.azOpen w.azClose], pi/2 * ones(2), AbsTol=1e-9);

w = lsg.interplanetaryWindows(sys, "Cape Canaveral", 1, deg2rad(45), day, Azimuths=deg2rad([60 120]));
verifyEqual(testCase, height(w), 0);

w = lsg.interplanetaryWindows(sys, "Yavne", 1, 0.1, day, Azimuths=[0 2*pi]);
verifyEqual(testCase, w.close - w.open, days([1; 1]));

verifyError(testCase, @() lsg.interplanetaryWindows(sys, "Yavne", 1, 0.1, day), ...
    "lsg:interplanetaryWindows:noSector");

% Azimuths that are not two finite angles in radians, no day, a pole.
for az = {[NaN 1], [0 Inf], [72 108]}
    verifyError(testCase, @() lsg.interplanetaryWindows(sys, "Kourou", 1, 0.1, day, Azimuths=az{1}), ...
        "lsg:interplanetaryWindows:azimuths");
end
verifyError(testCase, @() lsg.interplanetaryWindows(sys, "Kourou", 1, 0.1, NaT), "MATLAB:validators:mustBeNonmissing");
verifyError(testCase, @() lsg.interplanetaryWindows(customSites(-90, 100, 200), "s1", 1, 0.1, day), ...
    "lsg:interplanetaryWindows:pole");

% An asymptote that passes through the zenith or the nadir of the site,
% where the azimuth jumps: still no window of zero length.
w = lsg.interplanetaryWindows(sys, "Woomera", 1, sys.sites{"Woomera", "lat"}, day, Azimuths=[pi/2 3*pi/2]);
verifyEqual(testCase, hours(w.close - w.open), 24, AbsTol=1e-6);
for name = sys.sites.name(~isnan(sys.sites.azMin)).'
    for dec = sys.sites{name, "lat"} * [1 -1]
        w = lsg.interplanetaryWindows(sys, name, 1, dec, day);
        verifyGreaterThan(testCase, seconds(w.close - w.open), 1, name);
    end
end

% A window that opens just after 0 h opens again one sidereal day later.
omega = sys.earth.omega;
w = lsg.interplanetaryWindows(sys, "Cape Canaveral", 1, 0.1, day);
t = seconds(w.open(w.way == "short") - day);
w = lsg.interplanetaryWindows(sys, "Cape Canaveral", 1 + omega * (100 - t), 0.1, day);
verifyEqual(testCase, w.way, ["short"; "long"; "short"]);
verifyEqual(testCase, seconds(w.open([1 3]) - day), 100 + [0; 2*pi/omega], AbsTol=1e-3);

% A datetime with a time zone stands for its instant: 22:00 in New York is
% 02:00 UTC of the next day.
w   = lsg.interplanetaryWindows(sys, "Kourou", 1, 0.1, datetime(2027, 6, 19, 22, 0, 0, TimeZone="America/New_York"));
ref = lsg.interplanetaryWindows(sys, "Kourou", 1, 0.1, day);
w.open.TimeZone = "";
verifyEqual(testCase, seconds(w.open - ref.open), zeros(height(ref), 1), AbsTol=1e-6);
end
