function ax = plotGlobe(sys, site, az, opts)
%PLOTGLOBE Orbit planes through a launch site, drawn on the globe (3D).
%
%   ax = lsg.plotGlobe(sys, site, az)
%   ax = lsg.plotGlobe(..., Axes=ax, View=[azView elView])
%
% INPUT
%   sys    anything lsg.loadSites accepts, or its output
%   site   name of the launch site
%   az     inertial launch azimuth(s) [rad]
%   Axes   axes to draw in (default: current axes)
%   View   camera azimuth and elevation [deg], as for view(); default:
%          chosen from the geometry (see below)
%
% WHAT IS DRAWN
%   One azimuth: the trace of the orbit plane on the Earth at the launch
%   instant (the great circle through the site, heading az; the ground
%   track proper drifts West as the Earth turns), with arrowheads in the
%   direction of motion; the equator (dotted); the site's East-North-Up
%   triad E, N, r and the launch direction v; the angles Az (from N to v,
%   at the site), phi (latitude, along the site's meridian) and i
%   (inclination, from the Earth's axis z to the orbit normal h = r x v).
%   The default view looks along the line of nodes, where i is seen in
%   nearly true size. The globe is translucent and the angles with their
%   vertex at the Earth's center, phi and i, are bounded by dotted radii
%   from the center (to the site and to the equator on its meridian; along
%   z and h up to the surface); coastlines are drawn on the near side only.
%
%   Several azimuths: the first half revolution of each trace, from the
%   site to its antipode, colored by its inclination on a scale from |phi|
%   to 180 deg - |phi|, the site's range, with an arrowhead in the
%   direction of motion; the site's parallel (dashed) and the equator
%   (dotted). The traces at Az and Az + 180 deg run in opposite directions
%   along one great circle and together make it whole. Triangles mark the
%   point of each great circle farthest from the equator on the site's
%   side, at |latitude| min(i, 180 deg - i), pointing to that pole: one
%   per circle, on the trace heading toward that pole and in its color.
%   The other trace of the circle reaches that point only after its first
%   half revolution: it shares the triangle. Due East and due West share
%   the triangle at the site, the circle's only point at the site's
%   latitude. Every other triangle lies poleward of the parallel, so every
%   orbit through the site has i >= |phi| (Clairaut's relation for a great
%   circle). Pass the azimuths in pairs Az, Az + 180 deg to draw every
%   circle whole.
%   Curves and markers are translucent; the markers are drawn in front of
%   the curves.
%
% Earth-fixed frame at the launch instant, x toward Greenwich, Earth
% radius 1. Set the view with the View option rather than view() or the
% rotate tool after the call: the markers are placed in front of the
% curves, and with one azimuth the site's name is placed and the far-side
% coastlines are removed, for the camera of the call.
% No global graphics default is changed.
%
% DEPENDENCY
%   One azimuth needs plotAngleArc3d (BSD-3-Clause) on the MATLAB path:
%   https://github.com/alebeigit/plotAngleArc3d
%
% SOURCE
%   Geometry of Vallado (2013), Fig. 6-8 and Eq. (6-11), pp. 338-339.
%
% EXAMPLE
%   sys = lsg.loadSites();
%   figure, lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45));    % i = 51.6 deg
%   figure, lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(0:30:330));

arguments
    sys
    site (1,1) string
    az (1,:) double {mustBeReal, mustBeNonempty}
    opts.Axes (1,1) matlab.graphics.axis.Axes = gca
    opts.View (1,2) double = [NaN NaN]
end

one = isscalar(az);
assert(~one || exist("plotAngleArc3d", "file") == 2, "lsg:plotGlobe:dependency", ...
    "plotGlobe needs plotAngleArc3d on the path: https://github.com/alebeigit/plotAngleArc3d");

sys = lsg.loadSites(sys);
[lat, lon] = deal(sys.sites{site, "lat"}, sys.sites{site, "lon"});
[E, N, U] = lsg.topocentricFrame(lat, lon);
v   = sin(az) .* E + cos(az) .* N;                 % launch directions, 3 x n
inc = lsg.inclination(lat, az);
st  = style();

ax = opts.Axes;
hold(ax, "on");
axis(ax, "equal", "off");
latex = {"Interpreter", "latex", "FontSize", 11, "Color", st.ink};

% Earth, coastlines, equator; lines sit just above the surface. With one
% azimuth the globe is translucent, so the center, vertex of phi and i,
% shows through; on white it keeps the tint of the opaque globe.
[X, Y, Z] = sphere(90);
alpha = 1 - 0.6*one;
surf(ax, X, Y, Z, FaceColor=1 - (1 - st.globe) / alpha, EdgeColor="none", FaceAlpha=alpha);
[clon, clat] = coastlines();
onSphere = @(lo, la, r) deal(r*cos(la).*cos(lo), r*cos(la).*sin(lo), r*sin(la));
[x, y, z] = onSphere(clon, clat, 1.002);
hCoast = plot3(ax, x, y, z, Color=st.gray, LineWidth=0.5, Tag="coastline");
t = linspace(0, 2*pi, 361);
[x, y, z] = onSphere(t, 0*t, 1.003);
hEq = plot3(ax, x, y, z, ":", Color=st.ink, LineWidth=0.75, Tag="equator");

% Traces: p(s) = cos(s) U + sin(s) v, s = angle traveled from the site.
% Open patches, not lines: lines have no documented transparency.
[u, lamU] = lsg.siteInPlane(lat, az);
hs = 1 - 2 * (lat < 0);                            % hemisphere of the site
toPole = hs * cos(az) > 1e-12;                     % heading toward the site's pole
toTop = mod(hs * pi/2 - u, 2*pi);                  % angle traveled to the point farthest from the equator
s = linspace(0, (1 + one) * pi, 181);              % full circle or half
cmap = interp1(1:6, st.teal, linspace(1.2, 6, 256));    % the palest end is too faint
lims = rad2deg([abs(lat), pi - abs(lat)]);         % the site's inclinations
lims = lims + [-1 1] * (diff(lims) < 1);           % a site at a pole: polar orbits only
if one
    colors = st.teal(4, :);
    sArrow = [0.5 1.5] * pi;                       % beside the globe, both sides
else
    % The color scale spans the site's inclinations only.
    colors = cmap(1 + round(255 * min(max((rad2deg(inc) - lims(1)) / diff(lims), 0), 1)), :);
    % 60 deg along each trace, or just past its triangle if that is near.
    sArrow = pi/3 + 0*az;
    near = toPole & abs(toTop - pi/3) < 0.15;
    sArrow(near) = toTop(near) + 0.2;
end
for k = 1:numel(az)
    p = 1.004 * (U * cos(s) + v(:, k) * sin(s));
    patch(ax, [p(1, :) NaN], [p(2, :) NaN], [p(3, :) NaN], "k", FaceColor="none", ...
        EdgeColor=colors(k, :), EdgeAlpha=0.75, LineWidth=1.5, Tag="trace");
end
arrowheads(ax, U, v, sArrow, colors);

if one
    h = cross(U, v);
    arrow(ax, U, E, 0.4, "$\hat{\mathbf{E}}$", latex);
    arrow(ax, U, N, 0.4, "$\hat{\mathbf{N}}$", latex);
    rLabel = arrow(ax, U, U, 0.4, "$\hat{\mathbf{r}}$", latex);
    arrow(ax, U, v, 0.55, "$\hat{\mathbf{v}}$", latex);
    % Angles at the center: dotted radii up to the surface, arrows beyond.
    Q = [cos(lon); sin(lon); 0];                   % equator on the site's meridian
    radius = @(d, c) plot3(ax, [0 d(1)], [0 d(2)], [0 d(3)], ":", Color=c, LineWidth=1.25);
    radius(Q, st.accent);  radius(U, st.accent);
    radius([0; 0; 1], st.ink);  radius(h, st.ink);
    plot3(ax, 0, 0, 0, "o", MarkerSize=3, MarkerFaceColor=st.ink, MarkerEdgeColor=st.ink);   % center
    arrow(ax, [0; 0; 1], [0; 0; 1], 0.6, "$\hat{\mathbf{z}}$", latex);
    arrow(ax, h, h, 0.6, "$\hat{\mathbf{h}}$", latex);

    % 90 deg drawn as an arc like any other angle, not as a square: in an
    % animation the square would appear for one frame only.
    arc = {"Parent", ax, "LabelProperties", latex, "LineWidth", 1, "RightAngleMarker", false};
    % Each arc only where its angle is not zero (or, for i = pi, undefined).
    azLabel = gobjects(0);
    if abs(sin(az / 2)) > 1e-6
        [~, azLabel] = plotAngleArc3d(N, v, arc{:}, Origin=U, Radius=0.22, Normal=-U, ...
            Label="$\mathrm{Az}$", LabelOffset=1.45, Color=st.ink);
    end
    if sin(inc) > 1e-6
        plotAngleArc3d([0 0 1], h, arc{:}, Radius=1.3, Label="$i$", LabelOffset=1.1, Color=st.ink);
    end
    if abs(lat) > 1e-6
        plotAngleArc3d(Q, U, arc{:}, Radius=1.006, Label="$\phi$", LabelOffset=1.12, Color=st.accent);
    end

    % Look along the line of nodes, from the node nearer the site and 12
    % deg above the equator: the line is normal to z and h, so i is seen
    % nearly in true size.
    % An equatorial orbit has no node: face the site.
    toNode = mod(lamU + pi/2, pi) - pi/2;
    toNode(isnan(toNode)) = 0;
    view(ax, rad2deg(lon - toNode) + 90, 12);
    setView(ax, opts.View);
    reach = 1.9;
    % From some views a horizontal direction looks like r: the Az label,
    % halfway along its arc, would then sit on the label of r. Move it out.
    P = viewmtx(ax.View(1), ax.View(2));
    if ~isempty(azLabel) && norm(P(1:2, 1:3) * (azLabel.Position(:) - rLabel.Position(:))) < 0.15
        azLabel.Position = U + 1.8 * (azLabel.Position(:) - U);
    end
else
    [x, y, z] = onSphere(t, lat + 0*t, 1.003);
    hPar = plot3(ax, x, y, z, "--", Color=st.ink, LineWidth=0.75, Tag="parallel");
    % Camera aimed at the center of the globe: the markers placed toward
    % the camera (below) must not move the automatic target.
    set(ax, XLim=[-2 2], YLim=[-2 2], ZLim=[-2 2], CameraTarget=[0 0 0]);
    colormap(ax, cmap);
    clim(ax, lims);
    ticks = unique([lims(1) 90 lims(2)]);          % due East, due North or South, due West
    labels = compose("$%.1f^\\circ$", ticks);  labels(ticks == 90) = "$90^\\circ$";
    cb = colorbar(ax, Ticks=ticks, TickLabels=labels, TickLabelInterpreter="latex", ...
        Box="off", TickLength=0, FontSize=9, Color=st.ink);
    title(cb, "$i$", st.text{:}, Color=st.ink);
    % Thin and shorter than the globe.
    cb.Position = cb.Position .* [1 1 0.4 0.6] + [0 0.2*cb.Position(4) 0 0];
    view(ax, rad2deg(lon) + 90, rad2deg(lat) + 25 * hs);
    setView(ax, opts.View);
    reach = 1.05;
end

% Markers moved along the line of sight onto a plane in front of the
% whole globe (depth > 1 from the center), so that no curve and no part of
% the surface near the rim covers them; the view is orthographic, so they
% keep their place on screen.
toCamera = (ax.CameraPosition - ax.CameraTarget).' / norm(ax.CameraPosition - ax.CameraTarget);
front = @(P, depth) P + (depth - toCamera.' * P) .* toCamera;
q = front(U, 1.1);
hSite = plot3(ax, q(1), q(2), q(3), "o", MarkerSize=5, MarkerFaceColor="k", ...
    MarkerEdgeColor="w", Tag="site");
if one
    % Site name in front of the globe, clear of the trace: below the site
    % on its East side for a launch to the North-East, else
    % West of the site.
    if min(sin(az), cos(az)) > 1e-6
        label = front(U + 0.06 * E - 0.03 * N, 1.2);
        place = {"left", "top"};
    else
        label = front(U - 0.05 * E, 1.2);
        place = {"right", "middle"};
    end
    text(ax, label(1), label(2), label(3), texName(site), latex{:}, FontSize=10, Tag="siteName", ...
        HorizontalAlignment=place{1}, VerticalAlignment=place{2});
    % Coastlines on the near side only: through the translucent globe the
    % far ones would cross the figure.
    far = [hCoast.XData; hCoast.YData; hCoast.ZData].' * toCamera < 0;
    [hCoast.XData(far), hCoast.YData(far), hCoast.ZData(far)] = deal(NaN);
else
    % One triangle per great circle, at its point farthest from the
    % equator on the site's side (argument of latitude hs*pi/2): on the
    % trace heading toward that pole, after traveling less than pi;
    % due East (or due West, if East is not drawn) has it at the site.
    eastWest = abs(cos(az)) <= 1e-12;
    east     = eastWest & sin(az) > 0;
    own      = toPole | east | (eastWest & ~any(east));
    pv = 1.004 * (U * cos(toTop(own)) + v(:, own) .* sin(toTop(own)));
    pv = front(pv, 1.15);                          % over the site
    marker = ["^" "v"];                            % pointing to the site's pole
    scatter3(ax, pv(1, :), pv(2, :), pv(3, :), 130, colors(own, :), marker(1 + (hs < 0)), "filled", ...
        MarkerFaceAlpha=0.6, MarkerEdgeColor=st.ink, MarkerEdgeAlpha=0.6, LineWidth=0.5, ...
        Tag="polemost");
    % Legend keys: a hollow triangle (no inclination of its own) and an
    % arrowhead.
    hTop  = plot3(ax, NaN, NaN, NaN, marker(1 + (hs < 0)), MarkerSize=8, MarkerFaceColor="none", MarkerEdgeColor=st.ink);
    hMove = plot3(ax, NaN, NaN, NaN, ">", MarkerSize=5, MarkerFaceColor=st.teal(3, :), ...
        MarkerEdgeColor="none");
    pole = ["northernmost" "southernmost"];
    legend(ax, [hSite hPar hEq hTop hMove], [texName(site) "parallel of the site" "equator" ...
        pole(1 + (hs < 0)) + " point of the circle of $\mathrm{Az}$ and $\mathrm{Az} \pm 180^\circ$" ...
        "direction of motion"], st.small{:}, Location="southoutside", NumColumns=2, Box="off", ...
        TextColor=st.ink);
end
% Zoom so that a sphere of radius reach about the target fills the axes
% (the automatic camera fits the whole box of the data or the limits).
camva(ax, 2 * atand(reach / norm(ax.CameraPosition - ax.CameraTarget)));
end

function setView(ax, v)
% Camera chosen by the caller, if any.
if all(isfinite(v))
    view(ax, v);
end
end

function arrowheads(ax, U, v, s, colors)
% Flat arrowheads tangent to the globe along the traces cos(s) U +
% sin(s) v, pointing in the direction of motion; one patch. s holds one
% angle per trace, or several angles for a single trace.
[L, W] = deal(0.07, 0.028);                        % length and half-width
k = repmat(1:width(v), 1, numel(s) / width(v));    % trace of each arrowhead
V = zeros(0, 3);
for j = 1:numel(s)
    p = U * cos(s(j)) + v(:, k(j)) * sin(s(j));    % point of the trace
    d = -U * sin(s(j)) + v(:, k(j)) * cos(s(j));   % direction of motion
    w = cross(p, d);                               % across the trace
    V = [V; 1.006 * [p + 0.6*L*d, p - 0.4*L*d - W*w, p - 0.4*L*d + W*w].']; %#ok<AGROW>
end
patch(ax, Faces=reshape(1:height(V), 3, []).', Vertices=V, FaceVertexCData=colors(k, :), ...
    FaceColor="flat", EdgeColor="none", FaceAlpha=0.85, Tag="arrowheads");
end
