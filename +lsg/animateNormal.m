function file = animateNormal(sys, site, file, opts)
%ANIMATENORMAL Animated GIF, side view: the orbit normal as the azimuth turns.
%
%   file = lsg.animateNormal(sys, site, file)
%   file = lsg.animateNormal(..., Azimuths=..., View=..., Size=..., DelayTime=...)
%
% INPUT
%   sys        anything lsg.loadSites accepts, or its output
%   site       name of the launch site
%   file       GIF file to write (overwritten)
%   Azimuths   inertial azimuths of the frames [rad] (default 0:5:355 deg)
%   View       camera azimuth and elevation [deg] (default: from the West
%              of the site, looking East, turned 12 deg toward the site and
%              raised 4 deg, so that the disc described below is seen
%              nearly edge-on)
%   Size       width and height of the frames [px] (default [1000 840]);
%              the layout is made for the default, and smaller frames may
%              crowd the labels
%   DelayTime  time per frame [s] (default 0.12)
%
% OUTPUT
%   file       the file written
%
% EACH FRAME
%   The orbit normal h = r x v is perpendicular to r whatever the azimuth:
%   as the azimuth turns, h turns in the plane through the Earth's center
%   perpendicular to r, and its tip runs along the rim of the disc drawn
%   in that plane. That plane contains E and N; it meets the site's
%   meridian plane along N. Drawn: the globe, the equator (dotted), the
%   Earth's axis z, the site with r and the launch direction v, h and the
%   angle i from z to h (as lsg.plotGlobe); the latitude phi; the disc,
%   with the part that h sweeps over the site's range-safety sector
%   (lsg.loadSites) shaded; dashed, the radii of the disc along N and -N,
%   the directions of h due East and due West; the angle |phi| from z to
%   N.
%
% Watch for: h never comes closer to z than along N (Az = 90 deg,
% i = |phi|) nor goes farther than along -N (Az = 270 deg,
% i = 180 deg - |phi|): the bounds of i are the angles between z and the
% disc, seen here edge-on. The angle from z to N equals the latitude's
% size: N is at right angles to r as z is to the equator.
%
% Frames as in lsg.animateAzimuth: drawn at twice their size, averaged
% down, one palette for all.
%
% DEPENDENCY
%   plotAngleArc3d on the MATLAB path, as for lsg.plotGlobe.
%
% EXAMPLE
%   lsg.animateNormal(lsg.loadSites(), "Cape Canaveral", "normal_sweep.gif");

arguments
    sys
    site (1,1) string
    file (1,1) string
    opts.Azimuths (1,:) double {mustBeReal, mustBeNonempty} = deg2rad(0:5:355)
    opts.View (1,2) double = [NaN NaN]
    opts.Size (1,2) double {mustBeInteger, mustBePositive} = [1000 840]
    opts.DelayTime (1,1) double {mustBeNonnegative} = 0.12
end

assert(exist("plotAngleArc3d", "file") == 2, "lsg:animateNormal:dependency", ...
    "animateNormal needs plotAngleArc3d on the path: https://github.com/alebeigit/plotAngleArc3d");

sys = lsg.loadSites(sys);
s   = sys.sites(site, :);
st  = style();
latex = {"Interpreter", "latex", "FontSize", 11, "Color", st.ink};
arc   = {"LabelProperties", latex, "LineWidth", 1, "RightAngleMarker", false};
[E, N, U] = lsg.topocentricFrame(s.lat, s.lon);
z = [0; 0; 1];
R = 1.6;                                           % radius of the disc and reach of z and h
normal = @(a) sin(a) .* N - cos(a) .* E;           % h = r x v for azimuth a
if any(isnan(opts.View))
    opts.View = [rad2deg(s.lon) + 12, 4];          % azimuth lon: camera due West of the center
end

% The layout is that of a figure 1.5 times smaller than the frames.
fig = figure(Visible="off", Position=[0 0 round(opts.Size / 1.5)], Color="w");
cleanup = onCleanup(@() close(fig));
ax = axes(fig, Position=[0 0.09 1 0.83]);
hold(ax, "on");
axis(ax, "equal", "off");
view(ax, opts.View);
set(ax, XLim=[-2 2], YLim=[-2 2], ZLim=[-2 2], CameraTarget=[0 0 0]);
camva(ax, 2 * atand(1.85 / norm(ax.CameraPosition)));
toCamera = ax.CameraPosition(:) / norm(ax.CameraPosition);

% Translucent globe, near-side coastlines, equator: as lsg.plotGlobe.
[X, Y, Z] = sphere(90);
surf(ax, X, Y, Z, FaceColor=1 - (1 - st.globe) / 0.4, EdgeColor="none", FaceAlpha=0.4);
[clon, clat] = coastlines();
C = 1.002 * [cos(clat(:).') .* cos(clon(:).'); cos(clat(:).') .* sin(clon(:).'); sin(clat(:).')];
C(:, toCamera.' * C < 0) = NaN;
plot3(ax, C(1, :), C(2, :), C(3, :), Color=st.gray, LineWidth=0.5);
t = linspace(0, 2*pi, 361);
plot3(ax, 1.003 * cos(t), 1.003 * sin(t), 0 * t, ":", Color=st.ink, LineWidth=0.75);

% The disc where h turns, and the part of it that h sweeps over the
% range-safety sector, in the tint of the safety sector of lsg.animateAzimuth.
% Two sectors of the disc that do not overlap: coplanar translucent
% patches would fight in depth. Without a safety sector, the whole disc (no
% radius on its outline).
sector = @(a1, span) [zeros(3, 1), R * normal(a1 + linspace(0, span, 180))];
if isnan(s.azMin)
    disc = R * normal(t);
else
    span = sectorWidth(s.azMin, s.azMax);
    disc = sector(s.azMax, 2*pi - span);
    safe = sector(s.azMin, span);
end
keys = patch(ax, disc(1, :), disc(2, :), disc(3, :), st.teal(3, :), FaceAlpha=0.12, ...
    EdgeColor=st.teal(3, :), LineWidth=0.75);
words = "plane through the center perpendicular to $\hat{\mathbf{r}}$, where $\hat{\mathbf{h}}$ turns";
if ~isnan(s.azMin)
    keys(2) = patch(ax, safe(1, :), safe(2, :), safe(3, :), st.teal(1, :), FaceAlpha=0.55, ...
        EdgeColor=st.teal(4, :), LineWidth=0.75);
    words(2) = "$\hat{\mathbf{h}}$ over the range-safety sector";
end

% The bounds: the radii of the disc in the meridian plane, along N (h due
% East) and -N (h due West).
for d = [N, -N]
    plot3(ax, [0 R*d(1)], [0 R*d(2)], [0 R*d(3)], "--", Color=st.accent, LineWidth=1);
end
if abs(s.lat) > 1e-6                               % no angle at the equator
    plotAngleArc3d(z, N, arc{:}, Parent=ax, Radius=0.45, Label="$|\phi|$", LabelOffset=1.35, Color=st.accent);
end
% Both ends named beside their radius, on the side of the screen where
% the end along N lies; the name of h, which lies at an end when h points
% along the radius, extends the other way.
right = [cosd(opts.View(1)); sind(opts.View(1)); 0];  % screen right of view(az, el)
side  = 1 - 2 * (right.' * N <= 0);                  % -1: left (northern sites, default view)
align = ["right" "left"];
ends = ["$\mathrm{Az} = 90^\circ$: $i = |\phi|$", "$\mathrm{Az} = 270^\circ$: $i = 180^\circ - |\phi|$"];
for j = 1:2
    d = (3 - 2*j) * N;
    across = cross(toCamera, d - (toCamera.' * d) * toCamera);     % perpendicular to d on screen
    across = side * sign(right.' * across + (right.' * across == 0)) * across / norm(across);
    p = R * d + 0.08 * across;
    text(ax, p(1), p(2), p(3), ends(j), latex{:}, FontSize=10, Color=st.accent, ...
        HorizontalAlignment=align(1 + (side > 0)));
end

% Axis z, the site, r and the latitude: dotted radii up to the surface.
Q = [cos(s.lon); sin(s.lon); 0];                   % equator on the site's meridian
radius = @(d, c) plot3(ax, [0 d(1)], [0 d(2)], [0 d(3)], ":", Color=c, LineWidth=1.25);
radius(z, st.ink);  radius(U, st.accent);  radius(Q, st.accent);
plot3(ax, 0, 0, 0, "o", MarkerSize=3, MarkerFaceColor=st.ink, MarkerEdgeColor=st.ink);
arrow(ax, z, z, R - 1, "$\hat{\mathbf{z}}$", latex);
arrow(ax, U, U, 0.4, "$\hat{\mathbf{r}}$", latex);
if abs(s.lat) > 1e-6
    plotAngleArc3d(Q, U, arc{:}, Parent=ax, Radius=1.006, Label="$\phi$", LabelOffset=1.12, Color=st.accent);
end
q = U + (1.1 - toCamera.' * U) * toCamera;         % in front of the globe, as the labels below
plot3(ax, q(1), q(2), q(3), "o", MarkerSize=5, MarkerFaceColor="k", MarkerEdgeColor="w");

% The title of a 3D axes would sit above its plot box, out of the frame.
heading = annotation(fig, "textbox", [0 0.93 1 0.06], st.text{:}, String="", Color=st.ink, ...
    HorizontalAlignment="center", VerticalAlignment="middle", EdgeColor="none");
legend(ax, keys, words, st.small{:}, Location="none", Box="off", TextColor=st.ink, ...
    Position=[0.05 0.015 0.9 0.07], AutoUpdate="off");
static = ax.Children;
inFront(static);

writeGif(file, @drawFrame, numel(opts.Azimuths), opts.Size, opts.DelayTime);

    function img = drawFrame(k)
        % Frame k, as an RGB image of opts.Size.
        a = opts.Azimuths(k);
        delete(setdiff(ax.Children, static));
        v = sin(a) * E + cos(a) * N;
        h = normal(a);
        % Near due East and due West v points nearly at the camera: its
        % name would sit on the site.
        name = "$\hat{\mathbf{v}}$";
        if norm(v - (toCamera.' * v) * toCamera) < 0.45
            name = "";
        end
        arrow(ax, U, v, 0.55, name, latex);
        radius(h, st.ink);
        inc = lsg.inclination(s.lat, a);
        name = "$\hat{\mathbf{h}}$";
        if sin(inc) < 1e-6
            name = "";                             % h along z: the name of z serves
        end
        hName = arrow(ax, h, h, R - 1, name, latex);
        hName.HorizontalAlignment = align(1 + (side < 0));
        if sin(inc) > 1e-6
            plotAngleArc3d(z, h, arc{:}, Parent=ax, Radius=1.3, Label="$i$", LabelOffset=1.2, Color=st.ink);
        end
        inFront(setdiff(ax.Children, static));
        heading.String = sprintf("%s, $\\phi = %.1f^\\circ$: \\quad $\\mathrm{Az} = %.0f^\\circ$, \\ $i = %.1f^\\circ$", ...
            texName(site), rad2deg(s.lat), rad2deg(mod(a, 2*pi)), rad2deg(inc));
        img = frameImage(fig, opts.Size);
    end

    function inFront(objects)
        % Labels moved along the line of sight in front of everything
        % drawn, so that neither the globe nor the disc dims them; the view
        % is orthographic, so they keep their place on screen.
        for label = findobj(objects, "flat", "Type", "text").'
            P = label.Position(:);
            label.Position = P + (1.9 - toCamera.' * P) * toCamera;
        end
    end
end
