function tests = testLiterature
%TESTLITERATURE Published examples and tables, reproduced with the library.
%
%   results = runtests("tests")      % from the launchSiteGeometry folder
%
% Each test quotes the printed numbers it reproduces. Vallado (2013),
% Example 3-5 (sidereal time), is in testProducts.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
addpath(fileparts(fileparts(mfilename("fullpath"))));
testCase.TestData.sys = lsg.loadSites();
end

% --------------------------------------------------- launch azimuths ----

function testCurtisExample6_10(testCase)
% Curtis (2005), Example 6.10, p. 296: sun-synchronous orbit (i = 98.43
% deg) from Vandenberg (34.5 deg N): A = 190.2 deg (south) or 349.8 deg.
% Of the two, the site's safety sector in Vallado (2013), Table 6-2, 152 to
% 202 deg, allows the first.
sector = testCase.TestData.sys.sites{"Vandenberg", ["azMin" "azMax"]};
[azAsc, azDesc, safeAsc, safeDesc] = lsg.launchAzimuth(deg2rad(34.5), deg2rad(98.43), sector(1), sector(2));
verifyEqual(testCase, [safeDesc safeAsc], [true false]);
verifyEqual(testCase, rad2deg([azDesc azAsc]), [190.2 349.8], AbsTol=0.05);
end

function testCurtisProblem6_30(testCase)
% Curtis (2005), Problem 6.30, p. 314 (answers printed with it): the
% retrograde Molniya-type orbit, i = 116.6 deg, from Kennedy (28.5 deg),
% Vandenberg (34.5 deg) and Kourou (5.5 deg), northbound: 329.4, 327.1,
% 333.3 deg.
azAsc = lsg.launchAzimuth(deg2rad([28.5 34.5 5.5]), deg2rad(116.6));
verifyEqual(testCase, rad2deg(azAsc), [329.4 327.1 333.3], AbsTol=0.05);
end

% --------------------------------------------- range-safety sectors ----

function testValladoTable6_2(testCase)
% Vallado (2013), Table 6-2, p. 341: printed inclination limits from the
% table's own latitudes and safety sectors. San Marco, Sriharikota and Xichang
% are misprinted: their computed limits differ, and agree
% with Wakker (2015), Table 16.1, p. 384, within its 1-deg rounding
% (Xichang 28.5 deg printed there as 28).
sys = testCase.TestData.sys;
printed = [ ...
    "Alcantara"       2.3 107.0;  "Baikonur"      46.0 103.7;  "Kourou"      5.2  99.0
    "Jiuquan"        42.2  97.5;  "Kapustin Yar"  48.6  96.6;  "Kodiak"     59.6 110.2
    "Plesetsk"       62.9 103.2;  "Kwajalein"      8.7 104.8;  "Taiyuan"    38.8  97.8
    "Tanegashima"    30.4  98.6;  "Uchinoura"     31.3  73.0;  "Cape Canaveral" 28.5 62.3
    "Vandenberg"     67.3 107.9;  "Wallops"       37.8  74.3;  "Woomera"    52.7  98.6];
r = lsg.inclinationRange(sys, printed(:, 1).');
computed = round(rad2deg([r.incMinSafe r.incMaxSafe]), 1);
verifyEqual(testCase, computed, double(printed(:, 2:3)), AbsTol=0.051);

errata = ["San Marco" "Sriharikota" "Xichang"];
r = lsg.inclinationRange(sys, errata);
computed = rad2deg([r.incMinSafe r.incMaxSafe]);
verifyNotEqual(testCase, round(computed, 1), [2.9 40.1; 16.9 155.9; 31.7 28.5]);
verifyEqual(testCase, computed, [3 60; 17 166; 28 32], AbsTol=0.6);
end

% ------------------------------------------------------ plane change ----

function testValladoExample6_4(testCase)
% Vallado (2013), Example 6-4, p. 344: 15 deg at 5.892311 km/s costs
% 1.5382021 km/s. Vallado works in canonical units (0.745356 ER/TU) and
% converts at the end: the last digit differs by 3e-7 km/s.
dv = lsg.planeChangeDv(5.892311, 5.892311, deg2rad(15));
verifyEqual(testCase, dv, 1.5382021, AbsTol=5e-7);
end

function testValladoExample6_7(testCase)
% Vallado (2013), Example 6-7, pp. 356-357: 191 km at 28.5 deg to GEO
% (35780 km) with the plane change split 1.594920 deg at perigee and
% 26.905080 deg at apogee: 2.469669 and 1.802216 km/s. Speeds from the
% radii and the library's Earth constants (Vallado's). The printed total,
% 4.2718902 km/s, exceeds the sum of the two printed burns by 5e-6 km/s.
e  = testCase.TestData.sys.earth;
[ri, rf] = deal(e.radius + 191, e.radius + 35780);
a  = (ri + rf) / 2;
v  = @(r, a) sqrt(e.mu * (2 ./ r - 1 ./ a));
va = lsg.planeChangeDv(v(ri, ri), v(ri, a), deg2rad(1.594920));
vb = lsg.planeChangeDv(v(rf, a), v(rf, rf), deg2rad(26.905080));
verifyEqual(testCase, [va vb va + vb], [2.469669 1.802216 2.469669 + 1.802216], AbsTol=2e-6);
verifyEqual(testCase, va + vb, 4.2718902, AbsTol=5e-6);
end

% --------------------------------------------- interplanetary windows ----

function testClarke1963(testCase)
% Clarke (1963), p. 1561: an asymptote at declination 45 deg, from 28.4 deg of
% latitude, cannot be reached at azimuths between 53.5 and 126.5 deg. These
% are the extremes of the azimuth over the day on the two ways.
az = rad2deg(lsg.asymptoteAzimuth(deg2rad(28.4), deg2rad(45), linspace(0, 2*pi, 100001)));
east = az(az < 180);
verifyEqual(testCase, [max(east), min(mod(az(az > 180) - 180, 360))], [53.5 126.5], AbsTol=0.05);
end

function testSergeyevsky1983(testCase)
% Sergeyevsky, Snyder & Cunniff (1983), Fig. 14, p. 12: latitude 28.3 deg,
% asymptote at -15 deg. The first window opens at azimuth 70 deg with the
% site 285 deg West of the asymptote, read from a drawing.
[az, arc] = lsg.asymptoteAzimuth(deg2rad(28.3), deg2rad(-15), deg2rad(-285));
verifyEqual(testCase, rad2deg(mod(az + pi, 2*pi)), 70, AbsTol=1);
verifyGreaterThan(testCase, 2*pi - arc, pi);                       % the longer range angle
end

function testDragonfly2023(testCase)
% Ellison, Englander & McQuaide (2023), Tables 2 and 3: liftoff predicted
% for the first and the last day of the 2027 and 2028 launch periods, due
% East from 28.6266 deg N (geodetic), 80.6205 deg W, and node of the orbit.
% Their asymptotes are in the frame of J2000. The published times follow if
% the equator of J2000 is taken as that of the Earth, so that only the
% origin of right ascension moves, 4612.4 arcsec per century (Vallado
% (2013), Eq. (3-88)). The pole of date changes them by about a minute:
% Section 9 of the notes.
day = datetime([2027 6 20; 2027 7 10; 2028 7 5; 2028 7 25]);
published = day + [duration(17, 39, 20); duration(16, 12, 8); duration(16, 52, 17); duration(15, 19, 33)];
ra   = deg2rad([13.38526; 0.252079; 27.758164; 13.571114]);
dec  = deg2rad([5.819545; -0.064856; 11.247825; 5.824784]);
node = [2.520428; 0.372275; 6.241811; 2.70627];
lat  = atan(0.99330562 * tand(28.6266));           % geocentric: (1 - e^2) tan(geodetic)
s.name  = "Dragonfly";
s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", "CCSFS", "lat", rad2deg(lat), "lon", -80.6205, "azMin", 90, "azMax", 90);
precession = deg2rad(4612.4/3600) * years(day - datetime(2000, 1, 1, 12, 0, 0)) / 100;
for k = 1:4
    w = lsg.interplanetaryWindows(s, "CCSFS", ra(k) + precession(k), dec(k), day(k));
    open = w.open(w.way == "long");
    verifyEqual(testCase, seconds(open - published(k)), 0, AbsTol=15);
    [~, raU] = lsg.siteInPlane(lat, pi/2);
    raan = lsg.siderealTime(open) + deg2rad(-80.6205) - raU - precession(k);
    verifyEqual(testCase, rad2deg(mod(raan, 2*pi)), node(k), AbsTol=0.05);
end
end

function testJPLTables1965(testCase)
% Launch times printed by JPL for Cape Kennedy, the long way.
% Richard & Roth (1965), pp. 2181 and 2550: the eight Earth-Mars trajectories
% of the two pages, seven azimuths each, with the coast in the parking
% orbit. The first and the last burn cover 23 and 25 deg of arc, the last
% one ends 12 deg after perigee, and the parking orbit takes 14.689 s per
% degree (p. xxiv).
% Asymptotes are printed to 0.01 deg: half of it in declination is worth
% 10 s of time at azimuth 90 deg when, as in June, |dec| is close to |lat|.
% Richard, Clarke, Roth & Kirhofer (1965), p. 3: the same geometry toward
% the Moon, with the aiming point in place of the asymptote.
s.name  = "JPL";
s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", {"Mars" "Moon"}, "lat", {28.28 28.3106}, "lon", {-80.5 -80.5382}, ...
    "azMin", 90, "azMax", 90);
mars = {datetime(1971, 6, 26), 39.201, -26.93, 316.28, ["11:59:44" "13:15:45" "14:54:36" "16:57:46" ...
            "18:53:13" "19:40:38" "19:54:03"], [1744.9 1542.7 1252.1 866.5 494.2 341.0 298.9]
        datetime(1971, 6, 26), 37.612, -27.07, 315.70, ["11:58:11" "13:14:31" "14:53:56" "16:58:13" ...
            "18:55:08" "19:41:05" "19:53:22"], [1731.2 1528.2 1235.9 846.8 469.8 321.3 282.7]
        datetime(1971, 6, 26), 36.171, -27.20, 315.14, ["11:56:37" "13:13:15" "14:53:09" "16:58:30" ...
            "18:56:53" "19:41:22" "19:52:36"], [1718.5 1514.6 1220.8 828.5 446.7 302.9 267.7]
        datetime(1971, 6, 26), 34.863, -27.32, 314.60, ["11:55:02" "13:11:56" "14:52:17" "16:58:36" ...
            "18:58:25" "19:41:28" "19:51:44"], [1706.6 1502.1 1207.0 811.6 425.2 286.0 253.8]
        datetime(1971, 7, 12), 25.826, -15.35, 318.06, ["10:11:32" "11:08:30" "12:20:37" "13:47:39" ...
            "15:17:31" "16:30:31" "17:20:03"], [1887.4 1735.9 1523.9 1251.5 961.6 726.0 570.7]
        datetime(1971, 7, 12), 25.501, -14.93, 318.46, ["10:11:26" "11:07:51" "12:19:19" "13:45:41" ...
            "15:15:14" "16:28:33" "17:18:45"], [1892.9 1742.8 1532.7 1262.4 973.5 736.8 579.5]
        datetime(1971, 7, 12), 25.181, -14.50, 318.86, ["10:11:17" "11:07:09" "12:17:57" "13:43:40" ...
            "15:12:54" "16:26:32" "17:17:24"], [1898.6 1750.0 1541.9 1273.6 985.7 748.1 588.7]
        datetime(1971, 7, 12), 24.867, -14.05, 319.26, ["10:11:06" "11:06:25" "12:16:32" "13:41:35" ...
            "15:10:30" "16:24:27" "17:15:59"], [1904.6 1757.5 1551.4 1285.2 998.3 759.7 598.2]};
for k = 1:8
    [day, C3, dec, ra, launch, coast] = deal(mars{k, :});
    nuInf = acosd(-1 / (1 + 6560 * C3 / 398603.2));                % (34)
    for j = 1:7
        az = deg2rad(40 + 10*j);
        w  = lsg.interplanetaryWindows(s, "Mars", deg2rad(ra), deg2rad(dec), day, Azimuths=[az az]);
        w  = w(w.way == "long", :);
        verifyEqual(testCase, seconds(w.open - day), seconds(duration(launch(j))), AbsTol=8);
        arc = mod(rad2deg(w.arcOpen) - nuInf, 360) - 23 - 25 + 12;
        verifyEqual(testCase, 14.689 * arc, coast(j), AbsTol=0.5);
    end
end
aim = [0.786383 0.589261 0.185399];
day = datetime(1965, 1, 9);
launch = ["03:44:30.3" "05:13:22.6" "06:57:06.7" "08:28:26.6"];
for j = 1:4
    az = deg2rad(66 + 12*j);
    w  = lsg.interplanetaryWindows(s, "Moon", atan2(aim(2), aim(1)), asin(aim(3)), day, Azimuths=[az az]);
    t  = seconds(w.open(w.way == "long") - day);
    verifyEqual(testCase, t, seconds(duration(launch(j), InputFormat="hh:mm:ss.S")), AbsTol=0.5);
end
end
