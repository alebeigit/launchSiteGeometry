function tests = testPlots
%TESTPLOTS The figures: geometry drawn, no legend or label over data,
% LaTeX everywhere, graphics defaults untouched.
%
%   results = runtests("tests")      % from the launchSiteGeometry folder
%
% The globe with one azimuth and the animations need plotAngleArc3d on the
% path (https://github.com/alebeigit/plotAngleArc3d); without it the
% tests that draw them are reported as incomplete, or fail when the
% environment variable CI is true (GitHub Actions), where it must be there.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
addpath(fileparts(fileparts(mfilename("fullpath"))));
testCase.TestData.sys = lsg.loadSites();
end

function fig = newFigure(testCase, position)
fig = figure(Visible="off", Position=position);
addTeardown(testCase, @close, fig);
end

% ------------------------------------------------------------ helpers ----

function needsPlotAngleArc3d(testCase)
% Skip the test without plotAngleArc3d; on GitHub Actions, fail instead.
found = exist("plotAngleArc3d", "file") == 2;
if getenv("CI") == "true"
    assertTrue(testCase, found, "plotAngleArc3d is not on the path.");
else
    assumeTrue(testCase, found, "plotAngleArc3d is not on the path.");
end
end

function n = coveredPoints(ax)
% Number of points of curves, markers and reference lines of 2D axes ax
% that lie under its legend or under one of its text labels. Lines are
% sampled between vertices, so a box between two vertices is caught.
% Comparison in pixels, relative to the axes.
pos = plotBox(ax);
toPixels = @(x, y) [(x - ax.XLim(1)) / diff(ax.XLim) * pos(3), ...
                    (y - ax.YLim(1)) / diff(ax.YLim) * pos(4)];
P = zeros(0, 2);
t = linspace(0, 1, 25).';
for h = findall(ax, "Type", "line").'
    [x, y] = deal(h.XData(:).', h.YData(:).');
    P = [P; toPixels(x(:), y(:))]; %#ok<AGROW>
    if numel(x) > 1                   % diff of a scalar is 0x0, not 1x0
        P = [P; toPixels(reshape(x(1:end-1) + t .* diff(x), [], 1), ...
                         reshape(y(1:end-1) + t .* diff(y), [], 1))]; %#ok<AGROW>
    end
end
for h = findall(ax, "Type", "scatter").'
    P = [P; toPixels(h.XData(:), h.YData(:))]; %#ok<AGROW>
end
for h = findall(ax, "Type", "constantline").'
    s = linspace(0, 1, 200).';
    if h.InterceptAxis == "y"
        P = [P; toPixels(ax.XLim(1) + s * diff(ax.XLim), h.Value + 0*s)]; %#ok<AGROW>
    else
        P = [P; toPixels(h.Value + 0*s, ax.YLim(1) + s * diff(ax.YLim))]; %#ok<AGROW>
    end
end

boxes = zeros(0, 4);
if ~isempty(ax.Legend)
    boxes = getpixelposition(ax.Legend, true) - [pos(1:2) 0 0];
end
for h = findall(ax, "Type", "text").'
    if strlength(string(h.String)) > 0 && h.Parent == ax
        units = h.Units;
        h.Units = "pixels";
        boxes = [boxes; h.Extent]; %#ok<AGROW>
        h.Units = units;
    end
end
n = 0;
for b = boxes.'
    n = n + nnz(P(:, 1) > b(1) & P(:, 1) < b(1) + b(3) & P(:, 2) > b(2) & P(:, 2) < b(2) + b(4));
end
end

function pos = plotBox(ax)
% Pixels [left bottom width height] where 2D axes ax are drawn. With a fixed
% data aspect ratio (the map) that is less than their Position: the largest
% box of that ratio, centered in it.
pos = getpixelposition(ax, true);
if ax.DataAspectRatioMode == "manual"
    sides = [diff(ax.XLim) diff(ax.YLim)] ./ ax.DataAspectRatio(1:2);
    sides = sides * min(pos(3:4) ./ sides);
    pos = [pos(1:2) + (pos(3:4) - sides) / 2, sides];
end
end

function drawAll(sys, fig)
% Every figure of the library, each in its own tile of fig.
t = tiledlayout(fig, 3, 3);
if exist("plotAngleArc3d", "file") == 2
    lsg.plotGlobe(sys, "Kourou", deg2rad(30), Axes=nexttile(t));
end
lsg.plotGlobe(sys, "Kourou", deg2rad(0:45:315), Axes=nexttile(t));
lsg.plotAzimuthCurves(sys, Axes=nexttile(t));
lsg.plotReachMap(sys, Axes=nexttile(t));
lsg.plotRangeSafety(sys, Axes=nexttile(t));
lsg.plotPlaneChange(sys, Axes=nexttile(t));
lsg.plotRotationGain(sys, Parent=uipanel(fig));
lsg.plotAngles(Parent=uipanel(fig));
lsg.plotDeparture(Parent=uipanel(fig));
lsg.plotLaunchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13), ...
    Parent=uipanel(fig));
lsg.plotInterplanetaryWindows(sys, "Cape Canaveral", 0.2, 0.1, datetime(2027, 6, 20), Parent=uipanel(fig));
drawnow;
end

% -------------------------------------------------------------- tests ----

function testLegendsAndLabelsLeaveDataVisible(testCase)
% No legend or text label lies over a curve, marker or reference line.
% Checked at the sizes of the notebook figures.
sys = testCase.TestData.sys;
fig = newFigure(testCase, [0 0 640 480]);
ax = lsg.plotAzimuthCurves(sys, Axes=axes(fig));
drawnow;
verifyEqual(testCase, coveredPoints(ax), 0, "plotAzimuthCurves");

fig = newFigure(testCase, [0 0 640 600]);
ax = lsg.plotReachMap(sys, Axes=axes(fig));
drawnow;
verifyEqual(testCase, coveredPoints(ax), 0, "plotReachMap");

fig = newFigure(testCase, [0 0 1200 400]);
ax = lsg.plotRotationGain(sys, Parent=fig);
drawnow;
for k = 1:3
    verifyEqual(testCase, coveredPoints(ax(k)), 0, "plotRotationGain, panel " + k);
end

for height = [520 760]                % the map is also drawn in a square window
    fig = newFigure(testCase, [0 0 760 height]);
    ax = lsg.plotRangeSafety(sys, Axes=axes(fig)); %#ok<LAXES>
    drawnow;
    verifyEqual(testCase, coveredPoints(ax), 0, "plotRangeSafety");
end

fig = newFigure(testCase, [0 0 640 460]);
ax = lsg.plotPlaneChange(sys, Axes=axes(fig));
drawnow;
verifyEqual(testCase, coveredPoints(ax), 0, "plotPlaneChange");

fig = newFigure(testCase, [0 0 1000 420]);
ax = lsg.plotLaunchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13), Parent=fig);
drawnow;
for k = 1:2
    verifyEqual(testCase, coveredPoints(ax(k)), 0, "plotLaunchWindows, panel " + k);
end

for dec = deg2rad([5.8 45 -20])
    fig = newFigure(testCase, [0 0 1000 500]);
    ax = lsg.plotInterplanetaryWindows(sys, "Cape Canaveral", 0.2, dec, datetime(2027, 6, 20), Parent=fig);
    drawnow;
    boxes = [getpixelposition(ax(1).Legend, true); getpixelposition(ax(2).Legend, true)];
    verifyEqual(testCase, rectint(boxes(1, :), boxes(2, :)), 0, "the two legends overlap");
    for k = 1:2
        verifyEqual(testCase, coveredPoints(ax(k)), 0, "plotInterplanetaryWindows, panel " + k);
    end
end
end

function testDefaultFigureSize(testCase)
% The plots with one axes in MATLAB's default window: nothing covered,
% legend and labels whole inside the figure.
sys = testCase.TestData.sys;
size0 = get(groot, "FactoryFigurePosition");
plots = {@lsg.plotAzimuthCurves, @lsg.plotReachMap, @lsg.plotRangeSafety, @lsg.plotPlaneChange};
for k = 1:numel(plots)
    name = func2str(plots{k});
    fig = newFigure(testCase, [0 0 size0(3:4)]);
    ax = plots{k}(sys, Axes=axes(fig)); %#ok<LAXES>
    drawnow;
    verifyEqual(testCase, coveredPoints(ax), 0, name);
    boxes = getpixelposition(ax.Legend, true);
    origin = plotBox(ax);
    for h = findall(ax, "Type", "text").'
        h.Units = "pixels";
        boxes = [boxes; h.Extent + [origin(1:2) 0 0]]; %#ok<AGROW>
    end
    verifyGreaterThanOrEqual(testCase, min(boxes(:, 1:2)), [0 0], name);
    verifyLessThanOrEqual(testCase, max(boxes(:, 1:2) + boxes(:, 3:4)), size0(3:4) + 1, name);
end
end

function testPlotsKeepGraphicsDefaults(testCase)
fig = newFigure(testCase, [0 0 1600 900]);
before = get(groot, "default");
drawAll(testCase.TestData.sys, fig);
verifyEqual(testCase, get(groot, "default"), before, "Global graphics defaults were changed.");
end

function testPlotsUseLatex(testCase)
% Every text, legend, tick label and colorbar of every figure is set in
% LaTeX by the library itself, whatever the session's defaults.
names = "default" + ["Text" "AxesTickLabel" "Legend" "ColorbarTickLabel"] + "Interpreter";
for n = names
    set(groot, n, "tex");
    addTeardown(testCase, @set, groot, n, "remove");
end
fig = newFigure(testCase, [0 0 1600 900]);
verifyWarningFree(testCase, @() drawAll(testCase.TestData.sys, fig));
texts = findall(fig, "Type", "text", "-function", @(h) strlength(join(string(h.String), "")) > 0);
verifyNotEmpty(testCase, texts);
verifyEqual(testCase, unique(string(get(texts, "Interpreter"))), "latex", "text");
verifyEqual(testCase, unique(string(get(findall(fig, "Type", "legend"), "Interpreter"))), "latex", "legend");
verifyEqual(testCase, unique(string(get(findall(fig, "Type", "axes", "Visible", "on"), ...
    "TickLabelInterpreter"))), "latex", "tick labels");
verifyEqual(testCase, string(findall(fig, "Type", "colorbar").TickLabelInterpreter), "latex", "colorbar");
end

function testGlobeHighestPoints(testCase)
% Several azimuths: one triangle per great circle, at its point farthest
% from the equator on the site's side, |latitude| min(i, 180 deg - i),
% never closer to the equator than the site; the due-East triangle at the
% site. Each triangle is drawn in front of its point, on the line of
% sight. A northern and a southern site.
sys = testCase.TestData.sys;
az  = deg2rad(0:15:345);                           % 12 great circles
for name = ["Baikonur" "Woomera"]
    lat = sys.sites{name, "lat"};
    ax  = lsg.plotGlobe(sys, name, az, Axes=axes(newFigure(testCase, [0 0 600 500]))); %#ok<LAXES>
    c   = (ax.CameraPosition - ax.CameraTarget).' / norm(ax.CameraPosition - ax.CameraTarget);
    m   = findall(ax, "Tag", "polemost");
    m   = [m.XData; m.YData; m.ZData];
    verifyEqual(testCase, width(m), 12, name);
    % The point drawn: where the line of sight through the marker meets
    % the traces' sphere (radius 1.004), on the camera's side.
    b = c.' * m;
    p = m - (b - sqrt(b.^2 - vecnorm(m).^2 + 1.004^2)) .* c;
    latDots = asin(p(3, :) / 1.004);
    own = sign(lat) * cos(az) > 1e-12 | abs(az - pi/2) < 1e-12;   % toward the pole, and due East
    inc = lsg.inclination(lat, az(own));
    verifyEqual(testCase, sort(latDots), sort(sign(lat) * min(inc, pi - inc)), "AbsTol", 1e-9, name);
    verifyGreaterThanOrEqual(testCase, abs(latDots), abs(lat) - 1e-9, name);
end
end

function testGlobeMarkersAndScale(testCase)
% Several azimuths: markers in front of the whole globe (none cut by its
% rim), translucent traces with one arrowhead each, a hollow triangle in
% the legend, and a color scale over the site's inclinations.
sys = testCase.TestData.sys;
az  = deg2rad(0:15:345);
ax  = lsg.plotGlobe(sys, "Kourou", az, Axes=axes(newFigure(testCase, [0 0 600 500])));
c   = (ax.CameraPosition - ax.CameraTarget).' / norm(ax.CameraPosition - ax.CameraTarget);
for tag = ["polemost" "site"]
    m = findall(ax, "Tag", tag);
    verifyGreaterThan(testCase, c.' * [m.XData; m.YData; m.ZData], 1, tag);
end
verifyLessThan(testCase, [findall(ax, "Tag", "trace").EdgeAlpha], 1);
verifyEqual(testCase, height(findall(ax, "Tag", "arrowheads").Faces), numel(az));
key = findall(ax.Legend.PlotChildren, "flat", "Marker", "^");
verifyEqual(testCase, key.MarkerFaceColor, 'none');
lat = rad2deg(abs(sys.sites{"Kourou", "lat"}));
verifyEqual(testCase, clim(ax), [lat, 180 - lat], AbsTol=1e-9);
end

function testGlobeOneAzimuth(testCase)
needsPlotAngleArc3d(testCase);
sys = testCase.TestData.sys;
ax  = lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45), Axes=axes(newFigure(testCase, [0 0 600 500])));
labels = string(get(findall(ax, "Type", "text"), "String"));
verifyTrue(testCase, all(ismember(["Cape Canaveral" "$i$" "$\phi$" "$\mathrm{Az}$"], labels)));

% Zero angles draw no arc and raise no warning: a site on the equator
% (phi = 0) launching due North (Az = 0), due East and due West (i = 0, pi).
s.name = "Test";  s.earth = sys.earth;
s.sites = struct("name", "Equator", "lat", 0, "lon", 0, "azMin", NaN, "azMax", NaN);
for az = [0 pi/2 3*pi/2]
    fig = newFigure(testCase, [0 0 600 500]);
    verifyWarningFree(testCase, @() lsg.plotGlobe(s, "Equator", az, Axes=axes(fig))); %#ok<LAXES>
end

% Right angles are drawn as arcs, not as squares (a square is the only
% 3-point line plotAngleArc3d draws): i = 90 deg (due North) and Az = 90.
for az = [0 pi/2]
    ax2 = lsg.plotGlobe(sys, "Cape Canaveral", az, Axes=axes(newFigure(testCase, [0 0 600 500]))); %#ok<LAXES>
    lines = findall(ax2, "Type", "line");
    verifyFalse(testCase, any(arrayfun(@(l) numel(l.XData) == 3, lines)), ...
        sprintf("A right-angle square was drawn at Az = %g deg.", rad2deg(az)));
end

% The view looks along the line of nodes, which is normal to the orbit
% normal h (and to z, being horizontal).
lat = sys.sites{"Cape Canaveral", "lat"};
lon = sys.sites{"Cape Canaveral", "lon"};
[E, N, U] = lsg.topocentricFrame(lat, lon);
h = cross(U, sin(pi/4) * E + cos(pi/4) * N);
[azView, ~] = view(ax);
horizontal = [sind(azView); -cosd(azView); 0];      % horizontal part of the view direction
verifyEqual(testCase, horizontal.' * h, 0, AbsTol=1e-9);
end

function testReachMapSegments(testCase)
% Each site's segments span exactly the intervals of lsg.inclinationRange.
sys = testCase.TestData.sys;
ax  = lsg.plotReachMap(sys, "Vandenberg", Axes=axes(newFigure(testCase, [0 0 640 600])));
r   = lsg.inclinationRange(sys, "Vandenberg");
r   = rad2deg(r{1, ["incMin" "incMax" "incMinSafe" "incMaxSafe"]});
x   = rad2deg(abs(sys.sites{"Vandenberg", "lat"}));
segments = findall(ax, "Type", "line", "XData", [x x]);
ends = sort(cell2mat(get(segments, "YData")), 2);
verifyEqual(testCase, sortrows(ends), sortrows([r(1:2); r(3:4)]), AbsTol=1e-9);
end

function testRangeSafetyTracks(testCase)
% Each track starts at its site, climbs to |latitude| min(i, 180 deg - i)
% and, after one revolution, is back at the site's latitude, West of it by
% the Earth's rotation during one period.
sys = testCase.TestData.sys;
names = ["Cape Canaveral" "Vandenberg"];
ax  = lsg.plotRangeSafety(sys, names, Axes=axes(newFigure(testCase, [0 0 760 520])));
e   = sys.earth;
T   = 2*pi / sqrt(e.mu / (e.radius + 200)^3);
tracks = findall(ax, "Tag", "track");
verifyNumElements(testCase, tracks, 4);
for name = names
    s = sys.sites(name, :);
    for az = [s.azMin s.azMax]
        inc = lsg.inclination(s.lat, az);
        label = sprintf("$\\mathrm{Az} = %.0f^\\circ$: $i = %.1f^\\circ$", rad2deg(az), rad2deg(inc));
        h = findall(tracks, "flat", "DisplayName", label);
        verifyNumElements(testCase, h, 1, label);
        [x, y] = deal(h.XData(~isnan(h.XData)), h.YData(~isnan(h.YData)));
        verifyEqual(testCase, [x(1) y(1)], rad2deg([s.lon s.lat]), "AbsTol", 1e-9, label);
        verifyEqual(testCase, max(abs(y)), rad2deg(min(inc, pi - inc)), "AbsTol", 0.05, label);
        drift = mod(x(end) - x(1) + 180, 360) - 180;
        verifyEqual(testCase, [drift y(end)], [-rad2deg(e.omega * T), rad2deg(s.lat)], "AbsTol", 1e-9, label);
    end
end
end

function testRotationGainCurves(testCase)
% Panel (a): one curve per site, the exact gain over the inclinations the
% site reaches, starting at its dot; dashed, the first-order gain. Panel (b)
% is the difference of the two. The inset shows the same curves around 90 deg.
sys = testCase.TestData.sys;
names = ["Kourou" "Cape Canaveral" "Plesetsk"];
ax = lsg.plotRotationGain(sys, names, Altitude=400, Parent=newFigure(testCase, [0 0 1200 420]));
vEq = sys.earth.omega * sys.earth.radius;
v   = sqrt(sys.earth.mu / (sys.earth.radius + 400));
exact  = flipud(findall(ax(1), "Type", "line", "LineStyle", "-", "Tag", ""));   % in drawing order
dots   = flipud(findall(ax(1), "Type", "line", "Marker", "o"));
excess = flipud(findall(ax(2), "Type", "line", "LineStyle", "-"));
verifyEqual(testCase, [numel(exact) numel(dots) numel(excess)], [3 3 3]);
for k = 1:3
    lat = sys.sites{names(k), "lat"};
    inc = deg2rad(exact(k).XData);
    verifyEqual(testCase, inc([1 end]), [abs(lat) pi - abs(lat)], AbsTol=1e-12);
    gain = v - sqrt(v^2 - 2*v*vEq*cos(inc) + (vEq*cos(lat))^2);        % Eq. (13)
    verifyEqual(testCase, exact(k).YData, 1000 * gain, AbsTol=1e-6);
    verifyEqual(testCase, [dots(k).XData dots(k).YData], [exact(k).XData(1) exact(k).YData(1)], AbsTol=1e-6);
    verifyEqual(testCase, excess(k).YData, 1000 * (gain - vEq * cos(inc)), AbsTol=1e-6);
end
first = findall(ax(1), "Type", "line", "LineStyle", "--", "Tag", "");
verifyEqual(testCase, first.YData, 1000 * vEq * cosd(first.XData), AbsTol=1e-9);

% Inset: read back through its frame and the rectangle it enlarges.
frames = findall(ax(1), "Type", "rectangle", "Tag", "inset");
white  = arrayfun(@(h) isequal(h.FaceColor, [1 1 1]), frames);
[to, from] = deal(frames(white).Position, frames(~white).Position);
zoomed = flipud(findall(ax(1), "Type", "line", "LineStyle", "-", "Tag", "inset"));
zoomed = zoomed(arrayfun(@(h) numel(h.XData) > 2, zoomed));        % not the two guide lines
verifyEqual(testCase, numel(zoomed), 3);
for k = 1:3
    inc = from(1) + (zoomed(k).XData - to(1)) / to(3) * from(3);
    g   = from(2) + (zoomed(k).YData - to(2)) / to(4) * from(4);
    lat = sys.sites{names(k), "lat"};
    verifyEqual(testCase, inc([1 end]), [87 93], AbsTol=1e-9);
    verifyEqual(testCase, g, 1000 * (v - sqrt(v^2 - 2*v*vEq*cosd(inc) + (vEq*cos(lat))^2)), AbsTol=1e-6);
    verifyTrue(testCase, all(g > from(2) & g < from(2) + from(4)));
end
end

function testPlaneChangeCurves(testCase)
% The two curves are 2 v sin(dInc/2), with the speed of the parking orbit
% and of the transfer orbit's apogee; no other curve is drawn.
sys = testCase.TestData.sys;
ax  = lsg.plotPlaneChange(sys, Axes=axes(newFigure(testCase, [0 0 640 460])));
y = @(word) findall(ax, "Type", "line", "-regexp", "DisplayName", word).YData;
x  = deg2rad(findall(ax, "Type", "line", "DisplayName", "GTO apogee").XData);
e  = sys.earth;
[rp, rGeo] = deal(e.radius + 200, (e.mu / e.omega^2)^(1/3));
va = sqrt(2 * e.mu * rp / (rGeo * (rGeo + rp)));
verifyEqual(testCase, y("^circular"), 2 * sqrt(e.mu / rp) * sin(x/2), AbsTol=1e-12);
verifyEqual(testCase, y("^GTO apogee$"), 2 * va * sin(x/2), AbsTol=1e-12);
verifyNumElements(testCase, findall(ax, "Type", "line", "Marker", "none"), 2);
% The dots lie at each site's lowest inclination: |lat| for Kourou, whose
% safety sector contains due East, the safety sector's minimum for
% Vandenberg, whose safety sector does not.
r = lsg.inclinationRange(sys, ["Kourou" "Vandenberg"]);
dots = findall(ax, "Type", "line", "Marker", "o");
x0 = unique(rmmissing([dots.XData]));
for i0 = rad2deg([r.incMin(1) r.incMinSafe(2)])
    verifyLessThan(testCase, min(abs(x0 - i0)), 1e-9);
end
verifyGreaterThan(testCase, min(abs(x0 - rad2deg(r.incMin(2)))), 1);
end

function testAngles(testCase)
% Every angle of the notes is named, and no label covers another one.
ax = lsg.plotAngles(Parent=newFigure(testCase, [0 0 1000 520]));
drawnow;
names = {["u_0" "\alpha_u(u_0)" "\theta_G(t_0)" "\lambda_0" "\phi" "i" "\mathrm{Az}" "\Omega"]
         ["u" "\alpha_u(u)" "\theta_G(t)" "\lambda(t)" "\phi(t)" "i" "\omega_E (t - t_0)" "\Omega"]};
for k = 1:2
    texts = findall(ax(k), "Type", "text", "-function", @(h) strlength(join(string(h.String), "")) > 0);
    shown = erase(arrayfun(@(h) join(string(h.String), " "), texts), ["~" "$"]);
    verifyTrue(testCase, all(ismember(names{k}, shown)), "panel " + k);
    set(texts, Units="pixels");
    boxes = vertcat(texts.Extent);
    overlap = rectint(boxes, boxes);
    verifyLessThan(testCase, max(overlap - diag(diag(overlap)), [], "all"), 1, "panel " + k);
end

% The site at injection and the satellite later, on the sphere behind their
% markers, are 48 deg apart on an orbit of the inclination of (4). The
% Greenwich meridian is 48 deg West of the site, then turns 13 deg East.
P = zeros(3, 2);
greenwich = zeros(1, 2);
green = findall(ax(2), "Type", "line", "LineStyle", ":").Color;
for k = 1:2
    toCamera = (ax(k).CameraPosition - ax(k).CameraTarget).' / norm(ax(k).CameraPosition - ax(k).CameraTarget);
    dots = findall(ax(k), "Type", "line", "Marker", "o");
    q = cell2mat(get(dots, {"XData" "YData" "ZData"})).';
    q = q - toCamera * (toCamera.' * q);
    q = q + toCamera * sqrt(1 - sum(q.^2));
    P(:, k) = q(:, abs(q(3, :)) > 1e-6);                             % not the node, on the equator
    lines = findall(ax(k), "Type", "line", "LineStyle", "-", "Color", green);
    [~, tallest] = max(arrayfun(@(h) max(h.ZData), lines));
    p = lines(tallest);
    greenwich(k) = median(atan2d(p.YData, p.XData));
end
site = atan2d(P(2, 1), P(1, 1));
verifyEqual(testCase, asind(P(3, 1)), 30, AbsTol=1e-6);
verifyEqual(testCase, acosd(P(:, 1).' * P(:, 2)), 48, AbsTol=1e-6);
normal = cross(P(:, 1), P(:, 2)) / sind(48);
verifyEqual(testCase, normal(3), cosd(30) * sind(45), AbsTol=1e-6);
verifyEqual(testCase, mod([site - greenwich(1), diff(greenwich)], 360), [48 13], AbsTol=1e-6);
end

function testDeparture(testCase)
% Every angle of a departure is named, and no label covers another one. In
% the orbit plane the perigee lies nuInf before s, and the hyperbola runs
% above its asymptote, closer and closer.
ax = lsg.plotDeparture(Parent=newFigure(testCase, [0 0 1000 520]));
drawnow;
names = {["u_0" "\psi" "\Omega" "\alpha_\infty" "\delta_\infty" "\phi" "\mathrm{Az}" "\hat{\mathbf{s}}" "hyperbola" "asymptote"]
         ["\psi" "\nu_\infty" "coast, \psi - \nu_\infty" "\hat{\mathbf{s}}" "hyperbola" "asymptote"]};
for k = 1:2
    texts = findall(ax(k), "Type", "text", "-function", @(h) strlength(join(string(h.String), "")) > 0);
    shown = erase(arrayfun(@(h) join(string(h.String), " "), texts), ["~" "$"]);
    verifyTrue(testCase, all(ismember(names{k}, shown)), "panel " + k);
    set(texts, Units="pixels");
    boxes = vertcat(texts.Extent);
    overlap = rectint(boxes, boxes);
    verifyLessThan(testCase, max(overlap - diag(diag(overlap)), [], "all"), 1, "panel " + k);
end
asymptote = findobj(ax(2), "Type", "line", "LineStyle", "--");
curves = findobj(ax(2), "Type", "line", "LineStyle", "-");
[~, longest] = max(arrayfun(@(h) max(h.XData) * (numel(h.XData) > 2), curves));
hyperbola = curves(longest);
gap = hyperbola.YData - asymptote.YData(1);
verifyTrue(testCase, all(gap > 0) && all(diff(gap) < 0));
[~, r] = cart2pol(hyperbola.XData, hyperbola.YData);
nu  = -atan2(hyperbola.YData(1), hyperbola.XData(1));          % perigee, from s
ecc = -1 / cos(nu);
verifyEqual(testCase, min(r), r(1), AbsTol=1e-12);
verifyEqual(testCase, -asymptote.YData(1), r(1) * ecc / (ecc - 1) * sin(nu), AbsTol=1e-9);

% In space, the same hyperbola: perigee radius, eccentricity and direction
% of the asymptote. The azimuth arc ends in its plane.
lines = findobj(ax(1), "Type", "line", "LineStyle", "-");
curve = lines(arrayfun(@(h) isequal(h.Color, hyperbola.Color) && norm([h.XData(1) h.YData(1) h.ZData(1)]) > 1.2, lines));
H = [curve.XData; curve.YData; curve.ZData];
R = vecnorm(H);
verifyEqual(testCase, R(1), r(1), AbsTol=1e-9);
verifyEqual(testCase, R, r(1) * (1 + ecc) ./ (1 + ecc * (H(:, 1).' * H) ./ (R * R(1))), AbsTol=1e-9);
dashed = findobj(ax(1), "Type", "line", "LineStyle", "--");
s = [diff(dashed.XData([1 end])); diff(dashed.YData([1 end])); diff(dashed.ZData([1 end]))];
verifyEqual(testCase, H(:, 1).' * s / (R(1) * norm(s)), cos(nu), AbsTol=1e-9);
normal = cross(H(:, 1), H(:, end)) / norm(cross(H(:, 1), H(:, end)));
verifyEqual(testCase, normal.' * s, 0, AbsTol=1e-9);
end

function testLaunchWindowsFigure(testCase)
% (a) the dots are the windows of lsg.launchWindows: on the path of the
% site, on the trace of the plane, and where the site is at that time;
% (b) the site's dot is the shorter time between them. Orbits prograde and
% retrograde, sites North and South.
sys = testCase.TestData.sys;
[raan, day] = deal(deg2rad(120), datetime(2026, 12, 13));
cases = {"Baikonur", 51.6; "Woomera", 51.6; "Vandenberg", 98.43};
for k = 1:height(cases)
    [name, inc] = deal(cases{k, 1}, deg2rad(cases{k, 2}));
    [lat, lon] = deal(sys.sites{name, "lat"}, sys.sites{name, "lon"});
    ax = lsg.plotLaunchWindows(sys, name, inc, raan, day, Parent=newFigure(testCase, [0 0 1000 460]));
    w  = lsg.launchWindows(sys, name, inc, raan, day);
    dots = findall(ax(1), "Type", "line", "Marker", "o");
    x = sort(cellfun(@double, get(dots, "XData")));
    y = cellfun(@double, get(dots, "YData"));
    verifyEqual(testCase, y, rad2deg([lat; lat]), AbsTol=1e-9);
    verifyEqual(testCase, sind(x), tan(lat) / tan(inc) * [1; 1], AbsTol=1e-9);      % on the trace
    % launchWindows turns the Earth at sys.earth.omega (WGS-84, 7.292115e-5
    % rad/s); Vallado's sidereal-time polynomial runs at 7.2921158553e-5.
    % After a few hours the two differ by ~1e-5 deg, a few milliseconds.
    ra = mod(lsg.siderealTime(w.time) + lon - raan, 2*pi);
    verifyEqual(testCase, x, sort(rad2deg(ra)), AbsTol=1e-4);

    dot = findall(ax(2), "Type", "line", "-regexp", "DisplayName", "^" + name);
    gap = hours(w.time(2) - w.time(1));
    verifyEqual(testCase, dot.YData, min(gap, 2*pi/sys.earth.omega/3600 - gap), AbsTol=1e-6);
end
end

function testInterplanetaryFigure(testCase)
% (a) every trace leaves the path of the site and ends at the asymptote;
% (b) the dots are the ends of the windows of lsg.interplanetaryWindows, the
% curves are the azimuths of lsg.asymptoteAzimuth, the band is the safety
% sector; the legend gives the times and the ticks are 3 h apart. A safety
% sector that runs through North, and windows that close on the next
% day, included.
sys = testCase.TestData.sys;
[dec, day] = deal(0.1, datetime(2027, 6, 20));
for name = ["Cape Canaveral" "Baikonur" "Vandenberg" "Woomera"]
    ax = lsg.plotInterplanetaryWindows(sys, name, 1, dec, day, Parent=newFigure(testCase, [0 0 1000 500]));
    w  = lsg.interplanetaryWindows(sys, name, 1, dec, day);
    verifyEqual(testCase, height(w), 2, name);
    traces = findall(ax(1), "Type", "line", "-regexp", "DisplayName", " way (opens|closes)");
    verifyNumElements(testCase, traces, 4, name);
    for h = traces.'
        verifyEqual(testCase, h.YData([1 end]), rad2deg([sys.sites{name, "lat"} dec]), "AbsTol", 1e-3, name);
        verifyEqual(testCase, sind(h.XData(end)), 0, "AbsTol", 1e-4, name);
    end
    dots = findall(ax(2), "Type", "line", "Marker", "o");
    y = cell2mat(get(dots, "YData"));
    verifyEqual(testCase, sort(y(:)), sort(rad2deg([w.azOpen; w.azClose])), "AbsTol", 1e-9, name);

    s  = sys.sites(name, :);
    x0 = s.lon + lsg.siderealTime(day) - 1;
    [short, arc] = lsg.asymptoteAzimuth(s.lat, dec, x0 + sys.earth.omega * linspace(0, 86400, 2881)); %#ok<ASGLU>
    ways = {"short", short; "long", mod(short + pi, 2*pi)};
    for k = 1:2
        curve = findall(ax(2), "Type", "line", "DisplayName", "the " + ways{k, 1} + " way");
        drawn = ~isnan(curve.YData);
        verifyGreaterThan(testCase, nnz(drawn), 700, name);
        verifyEqual(testCase, curve.XData, linspace(0, 24, 2881), "AbsTol", 1e-9, name);
        verifyEqual(testCase, curve.YData(drawn), rad2deg(ways{k, 2}(drawn)), "AbsTol", 1e-9, name);
        row  = w(w.way == ways{k, 1}, :);
        dot  = dots(arrayfun(@(h) isequal(h.MarkerFaceColor, curve.Color), dots));
        time = mod(seconds([row.open row.close] - day), 2*pi/sys.earth.omega) / 3600;
        verifyEqual(testCase, [dot.XData; dot.YData], [time; rad2deg([row.azOpen row.azClose])], "AbsTol", 1e-6, name);
        for event = ["opens" "closes"; "open" "close"]
            label = ways{k, 1} + " way " + event(1) + " " + string(row.(event(2)), "HH:mm") + ":";
            verifyNumElements(testCase, traces(startsWith(string({traces.DisplayName}), label)), 1, label);
        end
    end
    band = findall(ax(2), "Type", "patch");
    edges = unique(round(rad2deg(mod([s.azMin s.azMax], 2*pi)), 6));
    drawn = unique(round(cell2mat(arrayfun(@(h) h.YData(:), band, UniformOutput=false)), 6));
    verifyTrue(testCase, all(ismember(edges, drawn)), name);
    ticks = findall(ax(1), "Type", "line", "Marker", "|");
    verifyEqual(testCase, mod(ticks.XData, 360), mod(rad2deg(x0) + 45.1231 * (0:7), 360), "AbsTol", 1e-2, name);
end
end

function testPlotsWithCustomSites(testCase)
% A custom struct without the sites of the default lists: each plot draws
% the sites it has. A safety sector of 0 to 360 deg is the full circle.
s.name  = "Custom";
s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", {"A", "B"}, "lat", {30, -10}, "lon", {10, 120}, ...
    "azMin", {0, NaN}, "azMax", {360, NaN});
lsg.plotAzimuthCurves(s, Axes=axes(newFigure(testCase, [0 0 760 520])));
lsg.plotReachMap(s, Axes=axes(newFigure(testCase, [0 0 760 520])));
lsg.plotRotationGain(s, Parent=newFigure(testCase, [0 0 1200 420]));
lsg.plotPlaneChange(s, Axes=axes(newFigure(testCase, [0 0 760 520])));
ax = lsg.plotLaunchWindows(s, "A", deg2rad(51.6), 1, datetime(2026, 12, 13), ...
    Parent=newFigure(testCase, [0 0 1000 420]));
verifyNumElements(testCase, findall(ax(2), "-regexp", "DisplayName", "^[AB] "), 2);

ax = lsg.plotRangeSafety(s, Axes=axes(newFigure(testCase, [0 0 760 520])));
wedge = findall(ax, "Type", "patch", "-not", "Tag", "arrowhead");
verifyNumElements(testCase, wedge, 1, "Only site A has a safety sector.");
% The wedge of the full circle surrounds the site on every side.
[x, y] = deal(wedge.XData - 10, wedge.YData - 30);
verifyEqual(testCase, [min(x) < -10, max(x) > 10, min(y) < -10, max(y) > 10], true(1, 4));
end

function testPlotsWithUnusualSites(testCase)
% A name with characters special to LaTeX, and a site at a pole, which
% has no azimuths: no warning and no error.
s.name  = "Custom";
s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", {"Pad_1 & 50%", "Pole"}, "lat", {30, 90}, "lon", {10, 0}, ...
    "azMin", {40, NaN}, "azMax", {100, NaN});
fig = newFigure(testCase, [0 0 1600 900]);
verifyWarningFree(testCase, @() drawCustom(s, tiledlayout(fig, 2, 2), ...
    newFigure(testCase, [0 0 1200 420]), newFigure(testCase, [0 0 1000 420])));
end

function drawCustom(s, t, fig1, fig2)
name = s.sites(1).name;
lsg.plotAzimuthCurves(s, Axes=nexttile(t));
lsg.plotReachMap(s, Axes=nexttile(t));
lsg.plotRangeSafety(s, Axes=nexttile(t));
lsg.plotPlaneChange(s, Axes=nexttile(t));
lsg.plotRotationGain(s, Parent=fig1);
lsg.plotLaunchWindows(s, name, pi/2, 1, datetime(2026, 12, 13), Parent=fig2);
drawnow;
end

function testAnimationSpecialCases(testCase)
% A safety sector narrower than the sampling of the curve, at a site whose
% name has an underscore; frames larger than the screen.
needsPlotAngleArc3d(testCase);
file = tempname + ".gif";
addTeardown(testCase, @delete, file);
s.name  = "Custom";
s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", "Pad_1", "lat", 30, "lon", 10, "azMin", 100.1, "azMax", 100.3);
verifyWarningFree(testCase, @() lsg.animateAzimuth(s, "Pad_1", file, Azimuths=1, Size=[500 260]));
screen = get(groot, "ScreenSize");
sz = 2 * ceil(screen(3:4));
lsg.animateNormal(s, "Pad_1", file, Azimuths=1, Size=sz);
info = imfinfo(file);
verifyEqual(testCase, double([info(1).Width info(1).Height]), sz);
end

function testAnimation(testCase)
needsPlotAngleArc3d(testCase);
file = tempname + ".gif";
addTeardown(testCase, @delete, file);
figures = numel(findall(groot, "Type", "figure"));
lsg.animateAzimuth(testCase.TestData.sys, "Kourou", file, Azimuths=deg2rad([30 90 200]), ...
    Size=[500 260], DelayTime=0.2);
info = imfinfo(file);
verifyNumElements(testCase, info, 3);
verifyEqual(testCase, double([info(1).Width info(1).Height]), [500 260]);
verifyEqual(testCase, [info.DelayTime], [20 20 20]);       % hundredths of a second
verifyNumElements(testCase, findall(groot, "Type", "figure"), figures, ...
    "The animation must close its figure.");
end

function testNormalAnimation(testCase)
% Frames at the size asked; the figure closed; no warning for a site on
% the equator (phi = 0, no angle to draw) without a safety sector, nor for a
% southern site.
needsPlotAngleArc3d(testCase);
file = tempname + ".gif";
addTeardown(testCase, @delete, file);
figures = numel(findall(groot, "Type", "figure"));
lsg.animateNormal(testCase.TestData.sys, "Kourou", file, Azimuths=deg2rad([30 90 200]), ...
    Size=[500 420], DelayTime=0.2);
info = imfinfo(file);
verifyNumElements(testCase, info, 3);
verifyEqual(testCase, double([info(1).Width info(1).Height]), [500 420]);
verifyEqual(testCase, [info.DelayTime], [20 20 20]);
verifyNumElements(testCase, findall(groot, "Type", "figure"), figures, ...
    "The animation must close its figure.");
s.name = "Test";  s.earth = testCase.TestData.sys.earth;
s.sites = struct("name", "Equator", "lat", 0, "lon", 0, "azMin", NaN, "azMax", NaN);
verifyWarningFree(testCase, @() lsg.animateNormal(s, "Equator", file, Azimuths=[0 pi/2], Size=[300 250]));
% A southern site whose safety sector wraps through North.
verifyWarningFree(testCase, @() lsg.animateNormal(testCase.TestData.sys, "Woomera", file, ...
    Azimuths=[0 pi/2], Size=[300 250]));
end

function testGlobeView(testCase)
% The View option sets the camera.
needsPlotAngleArc3d(testCase);
sys = testCase.TestData.sys;
for az = {deg2rad(40), deg2rad(0:60:300)}               % one azimuth, several
    ax = lsg.plotGlobe(sys, "Kourou", az{1}, Axes=axes(newFigure(testCase, [0 0 600 500])), View=[25 35]); %#ok<LAXES>
    [a, el] = view(ax);
    verifyEqual(testCase, [a el], [25 35], AbsTol=1e-9);
end
end

function testGlobeCentralAngles(testCase)
% One azimuth: translucent globe; dotted radii from the center bound phi
% (to the site and to the equator on its meridian) and i (along z and h);
% no coastline point on the far side. Several azimuths: opaque globe.
needsPlotAngleArc3d(testCase);
sys = testCase.TestData.sys;
[lat, lon] = deal(sys.sites{"Cape Canaveral", "lat"}, sys.sites{"Cape Canaveral", "lon"});
[E, N, U] = lsg.topocentricFrame(lat, lon);
h  = cross(U, sin(pi/4) * E + cos(pi/4) * N);
ax = lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45), Axes=axes(newFigure(testCase, [0 0 600 500])));
verifyLessThan(testCase, findall(ax, "Type", "surface").FaceAlpha, 1);

radii = findall(ax, "Type", "line", "LineStyle", ":", "-function", @(l) numel(l.XData) == 2);
ends  = cell2mat(arrayfun(@(l) [l.XData(2) l.YData(2) l.ZData(2)], radii, UniformOutput=false));
starts = cell2mat(arrayfun(@(l) [l.XData(1) l.YData(1) l.ZData(1)], radii, UniformOutput=false));
verifyEqual(testCase, starts, zeros(4, 3));
expected = [cos(lon) sin(lon) 0; U.'; 0 0 1; h.'];
verifyEqual(testCase, sortrows(round(ends, 12)), sortrows(round(expected, 12)), AbsTol=1e-12);

coast = findall(ax, "Tag", "coastline");
toCamera = (ax.CameraPosition - ax.CameraTarget).' / norm(ax.CameraPosition - ax.CameraTarget);
p = [coast.XData; coast.YData; coast.ZData].';
verifyGreaterThanOrEqual(testCase, p(~any(isnan(p), 2), :) * toCamera, 0);

ax = lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(0:45:315), Axes=axes(newFigure(testCase, [0 0 600 500])));
verifyEqual(testCase, findall(ax, "Type", "surface").FaceAlpha, 1);
end
