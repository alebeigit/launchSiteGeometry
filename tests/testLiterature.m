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
