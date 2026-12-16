function ax = plotAngles(opts)
%PLOTANGLES Schematic of every angle of the ground track and of the launch window.
%
%   ax = lsg.plotAngles(Parent=...)
%
% INPUT
%   Parent  figure or panel to draw in (default: current figure)
%
% OUTPUT
%   ax      the two axes, [a b]
%
% WHAT IS DRAWN
%   The sphere seen from the stars, with the equator, the northern half of
%   the orbit and its ascending node, (a) at injection, time t0, and (b) at a later time t. The node and
%   the vernal equinox stay still; the Greenwich meridian turns. Each angle
%   is an arrow from where it is measured to where it ends, drawn beside
%   the circle it is measured along. The color tells its origin:
%       coral   argument of latitude (inertial), along the orbit from the
%               node: u0, u
%       blue    right ascension (inertial), along the equator from the
%               vernal equinox: Omega, thetaG, and its growth omega*(t - t0); or
%               from the node: alphaU
%       green   longitude (Earth-fixed), along the equator from the
%               Greenwich meridian: lambda0, lambda(t)
%       dark    inclination and azimuth (inertial); latitude (the same in
%               both frames)
%
%   The site and the orbit are examples, chosen so that no two angles
%   overlap; the Earth turns more than it would in the time drawn. The
%   angles themselves come from lsg.siteInPlane and lsg.groundTrack.
%
% SOURCE
%   Geometry of Wakker (2015), Eqs. (16.5)-(16.7), p. 382, and Vallado
%   (2013), Fig. 6-8, p. 338.
%
% EXAMPLE
%   figure(Position=[0 0 1000 520]), lsg.plotAngles();

arguments
    opts.Parent = gcf
end

% Example launch: the angles drawn.
[lat, lon0, az, raan] = deal(deg2rad(30), deg2rad(48), deg2rad(45), deg2rad(40));
[nt, turn] = deal(deg2rad(48), deg2rad(13));       % travel of the satellite, turn of the Earth
inc = lsg.inclination(lat, az);
[u0, raU0] = lsg.siteInPlane(lat, az);
[latT, lonT] = lsg.groundTrack(lat, lon0, az, 1, nt, turn);
site   = raan + raU0;                              % right ascensions
theta0 = site - lon0;
theta  = theta0 + turn;
sat    = theta + lonT;

st = style();
[dark, blue, green, coral] = deal(st.ink, st.teal(5, :), st.teal(3, :), st.accent);
words = {["$u_0$" "$\alpha_u(u_0)$" "$\theta_G(t_0)$" "$\lambda_0$" "$\phi$" "launch site" "(a) at injection, $t = t_0$"]
         ["$u$" "$\alpha_u(u)$" "$\theta_G(t)$" "$\lambda(t)$" "$\phi(t)$" "satellite" "(b) at a later time $t$"]};
now = [u0, theta0, site, lat; u0 + nt, theta, sat, latT];

layout = tiledlayout(opts.Parent, 1, 2, TileSpacing="tight", Padding="compact");
ax = gobjects(1, 2);
sides = ["left" "right"];                          % name of the latitude: inside the globe
for k = 1:2
    [u, greenwich, ra, la] = deal(now(k, 1), now(k, 2), now(k, 3), now(k, 4));
    w = words{k};
    ax(k) = nexttile(layout);
    d = globe(ax(k), raan, inc, deg2rad(62));
    meridian(d, greenwich, green, "-", "Greenwich");
    meridian(d, ra, dark, "-", "");
    along(d, inc, 0, u, 5, coral, w(1));
    along(d, 0, 0, raan, -9, blue, "$\Omega$", 0.65);
    along(d, 0, raan, ra, -9, blue, w(2));
    along(d, 0, 0, greenwich, -22, blue, w(3), 0.85);
    along(d, 0, greenwich, ra, -22, green, w(4));
    arrow2(d, onSphere(ra, linspace(0, la, 200)), dark);               % latitude
    label(d, onSphere(ra, la / 2), "~" + w(5) + "~", dark, sides(k), "middle");
    [E, N, U] = lsg.topocentricFrame(0, raan);
    angleAt(d, U, E, N, inc, "$i$");
    if k == 1
        [E, N, U] = lsg.topocentricFrame(lat, site);
        angleAt(d, U, N, E, az, "$\mathrm{Az}$");
    else
        meridian(d, theta0, green, ":", "");
        h = along(d, 0, theta0, theta, 8, blue, "$\omega_E (t - t_0)$");
        set(h, BackgroundColor=st.globe, Margin=0.5);     % the meridians pass behind it
    end
    point(d, raan, 0, dark, "node", [-0.03 -0.045], "right");
    point(d, ra, la, coral, w(6), [0.04 -0.05 + 0.15 * (k == 2)], "left");
    label(d, [0; 0; -1.2], w(7), dark, "center", "middle");
end
end

% ------------------------------------------------------------ drawing ----
% d: axes, node, and unit vector to the camera. All curves lie just above
% the globe, which hides those on its far side.

function d = globe(ax, node, inc, facing)
% Globe with the equator and the orbit, seen from right ascension facing.
st = style();
hold(ax, "on");
axis(ax, "equal", "off");
[X, Y, Z] = sphere(120);
surf(ax, X, Y, Z, FaceColor=st.globe, EdgeColor="none");
view(ax, rad2deg(facing) + 90, 14);
set(ax, XLim=[-1.3 1.3], YLim=[-1.3 1.3], ZLim=[-1.3 1.3], CameraTarget=[0 0 0]);
c = (ax.CameraPosition - ax.CameraTarget).' / norm(ax.CameraPosition - ax.CameraTarget);
camva(ax, 2 * atand(1.27 / norm(ax.CameraPosition - ax.CameraTarget)));
d = struct(ax=ax, node=node, toCamera=c);
t = linspace(0, 2*pi, 361);
side = null(c.');
curve(d, side * [cos(t); sin(t)], st.gray, "-", 0.75);            % rim
curve(d, circle(0, 0, t, 0), st.ink, "-", 0.75);                  % equator
curve(d, circle(node, inc, t(t <= pi), 0), st.ink, "-", 2);      % orbit, northern half
plot3(ax, [0 0], [0 0], [1 1.12], "-", Color=st.ink, LineWidth=0.75);
label(d, 1.18 * [0; 0; 1], "$\hat{\mathbf{z}}$", st.ink, "center", "middle");
plot3(ax, [1 1.2], [0 0], [0 0], "-", Color=st.ink, LineWidth=0.75);          % vernal equinox
label(d, [1.22; 0; 0], ["vernal" "equinox"], st.ink, "center", "top");
end

function p = circle(node, inc, t, off)
% Points at angles t from the node along the great circle of inclination
% inc, moved by off to its left (toward its normal).
n = [cos(node); sin(node); 0];
m = [-cos(inc)*sin(node); cos(inc)*cos(node); sin(inc)];
p = cos(off) * (n * cos(t) + m * sin(t)) + sin(off) * cross(n, m);
end

function p = extension(node, inc, t, off)
% The same point at several distances off: an extension line.
p = cell2mat(arrayfun(@(o) circle(node, inc, t, o), off, UniformOutput=false));
end

function p = onSphere(ra, lat)
p = [cos(lat).*cos(ra); cos(lat).*sin(ra); sin(lat) + 0*ra];
end

function curve(d, p, color, dash, width)
p = 1.004 * p;
plot3(d.ax, p(1, :), p(2, :), p(3, :), dash, Color=color, LineWidth=width);
end

function arrow2(d, p, color)
% Curve p with a flat arrowhead at its end.
tip = p(:, end);
L = 0.05;
k = find(vecnorm(p - tip) > L, 1, "last");         % base of the head, on the curve
w = cross(tip, tip - p(:, k));
w = 0.35 * L * w / norm(w);
curve(d, p(:, 1:k), color, "-", 1.5);
V = 1.006 * [tip, p(:, k) + w, p(:, k) - w];
patch(d.ax, V(1, :), V(2, :), V(3, :), color, EdgeColor="none");
end

function h = along(d, inc, from, to, off, color, words, where)
% Angle along the orbit or (inc = 0) the equator, from and to measured
% from the node (from the vernal equinox on the equator), drawn off degrees
% beside the circle; the label stands at the fraction where (default 0.5).
if nargin < 8, where = 0.5; end
node = d.node * (inc ~= 0);
off  = deg2rad(off);
arrow2(d, circle(node, inc, linspace(from, to, 400), off), color);
for s = [from to]
    curve(d, extension(node, inc, s, linspace(0, off + sign(off) * 0.02, 30)), color, "-", 0.75);
end
h = label(d, circle(node, inc, from + where * (to - from), off + sign(off) * deg2rad(7.5)), words, color, ...
    "center", "middle");
end

function meridian(d, ra, color, dash, words)
curve(d, onSphere(ra, linspace(0, pi/2, 91)), color, dash, 0.75);
if words ~= ""
    label(d, onSphere(ra, deg2rad(48)), "~" + words, color, "left", "middle");
end
end

function angleAt(d, at, from, toward, angle, words)
% Angle at a point of the sphere, from one tangent direction toward another.
ray = @(a, r) cos(r) * at + sin(r) * (cos(a) .* from + sin(a) .* toward);
arrow2(d, ray(linspace(0, angle, 200), deg2rad(13)), style().ink);
label(d, ray(angle / 2, deg2rad(18)), words, style().ink, "center", "middle");
end

function point(d, ra, lat, color, words, shift, horizontal)
% Marker in front of the globe, its name moved by shift on the screen.
p = onSphere(ra, lat);
q = p + (1.2 - d.toCamera.' * p) * d.toCamera;
plot3(d.ax, q(1), q(2), q(3), "o", MarkerSize=6, MarkerFaceColor=color, MarkerEdgeColor=style().ink);
right = cross([0; 0; 1], d.toCamera) / norm(cross([0; 0; 1], d.toCamera));
label(d, p + shift(1) * right + shift(2) * cross(d.toCamera, right), words, style().ink, horizontal, "middle");
end

function h = label(d, p, words, color, horizontal, vertical)
q = p + (1.2 - d.toCamera.' * p) * d.toCamera;
h = text(d.ax, q(1), q(2), q(3), words, style().text{:}, Color=color, HorizontalAlignment=horizontal, ...
    VerticalAlignment=vertical);
end
