function [globe_, meridian_, along_, arrow2_, angleAt_, point_, label_, onSphere_] = sphereTools()
%SPHERETOOLS Functions that draw angles on a sphere, shared by the schematics.
%
% Used by lsg.plotAngles and lsg.plotDeparture. globe draws the sphere, the
% equator and an orbit, and returns d: axes, node, and unit vector to the
% camera, which the others take. All curves lie just above the globe, which
% hides those on its far side.

[globe_, meridian_, along_, arrow2_, angleAt_, point_, label_, onSphere_] = deal( ...
    @globe, @meridian, @along, @arrow2, @angleAt, @point, @label, @onSphere);
end

function d = globe(ax, node, inc, facing, elevation)
% Globe with the equator and the orbit, seen from right ascension facing and
% from elevation (degrees, default 14) above the equator.
if nargin < 5, elevation = 14; end
st = style();
hold(ax, "on");
axis(ax, "equal", "off");
[X, Y, Z] = sphere(120);
surf(ax, X, Y, Z, FaceColor=st.globe, EdgeColor="none");
view(ax, rad2deg(facing) + 90, elevation);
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
