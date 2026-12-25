function ax = plotDeparture(opts)
%PLOTDEPARTURE Schematic of a departure: site, asymptote, parking orbit and hyperbola.
%
%   ax = lsg.plotDeparture(Parent=...)
%
% INPUT
%   Parent  figure or panel to draw in (default: current figure)
%
% OUTPUT
%   ax      the two axes, [a b]
%
% WHAT IS DRAWN
%   One launch, seen in two ways. s is the direction of the departure
%   asymptote, drawn from the Earth's center.
%   (a) The sphere seen from the stars, as in lsg.plotAngles. s meets it at
%       right ascension alphaInf and declination deltaInf, and the orbit
%       passes through the site and through that point. u0 runs along the
%       orbit from the node to the site, psi from the site to s: their sum
%       is uInf. Around the sphere, in the same plane: the coast in the
%       parking orbit, the hyperbola and its asymptote, parallel to s.
%   (b) The orbit plane alone, seen from the side of the orbit normal. The
%       coast runs from above the site to the perigee of the hyperbola,
%       where the departure burn takes place. nuInf is the true anomaly
%       of the asymptote: the coast is the arc psi - nuInf.
%   Dotted: from the site up to the parking orbit, and the line of perigee.
%   Coral: angles along the orbit. Blue: right ascensions and the hyperbola.
%   Dark: the other angles.
%
%   The site, the asymptote and the eccentricity are examples, chosen so
%   that no two angles overlap. The parking orbit is drawn higher than it is.
%
% SOURCE
%   Sergeyevsky, Snyder & Cunniff (1983), Figs. 10 and 17, pp. 9 and 15;
%   Clarke (1963), Fig. 2, p. 1560; Wakker (2015), Fig. 18.1, p. 441.
%
% EXAMPLE
%   figure(Position=[0 0 1000 520]), lsg.plotDeparture();

arguments
    opts.Parent = gcf
end

[globe, meridian, along, arrow2, angleAt, point, label, onSphere] = sphereTools();

% Example departure: the angles drawn.
[inc, node, u0, uInf] = deal(deg2rad(40), deg2rad(20), deg2rad(25), deg2rad(145));
ecc = 4.5;
rp  = 1.65;                                        % parking orbit, in Earth radii
psi = uInf - u0;
nu  = acos(-1 / ecc);                              % true anomaly of the asymptote
lat = asin(sin(inc) * sin([u0 uInf]));
ra  = node + atan2(cos(inc) * sin([u0 uInf]), cos([u0 uInf]));
az  = atan2(cos(inc), sin(inc) * cos(u0));
v   = linspace(0, nu - 0.02, 800) ;                % true anomaly along the hyperbola
r   = rp * (1 + ecc) ./ (1 + ecc * cos(v));
ahead = r .* cos(v - nu);                          % distance along the asymptote
rAxis = rp * ecc / (ecc - 1);                      % where the line of perigee meets the asymptote

st = style();
[dark, blue, coral] = deal(st.ink, st.teal(4, :), st.accent);
layout = tiledlayout(opts.Parent, 1, 2, TileSpacing="tight", Padding="compact");
ax = [nexttile(layout), nexttile(layout)];

% (a) The sphere, and the departure in space around it.
d = globe(ax(1), node, inc, deg2rad(82), 14);
right = cross([0; 0; 1], d.toCamera) / norm(cross([0; 0; 1], d.toCamera));
set(ax(1), Clipping="off", CameraTarget=ax(1).CameraTarget + 0.35 * right.' + [0 0 0.2], ...
    CameraPosition=ax(1).CameraPosition + 0.35 * right.' + [0 0 0.2], CameraViewAngle=1.25 * ax(1).CameraViewAngle);
space = @(u, r) r .* ([cos(node); sin(node); 0] * cos(u) + ...
    [-cos(inc) * sin(node); cos(inc) * cos(node); sin(inc)] * sin(u));
draw  = @(p, dash, color, width) plot3(ax(1), p(1, :), p(2, :), p(3, :), dash, Color=color, LineWidth=width);
s = space(uInf, 1);
for k = 1:2, meridian(d, ra(k), dark, "-", ""); end
along(d, inc, 0, u0, 3.5, coral, "$u_0$", 0.05);
along(d, inc, u0, uInf, 3.5, coral, "$\psi$", 0.6);
along(d, 0, 0, node, -9, blue, "$\Omega$", 0.6);
along(d, 0, 0, ra(2), -24, blue, "$\alpha_\infty$", 0.55);
[E, N, U] = lsg.topocentricFrame(lat(1), ra(1));
angleAt(d, U, N, E, az, "$\mathrm{Az}$");
arrow2(d, onSphere(ra(1), linspace(0, lat(1), 200)), dark);
label(d, onSphere(ra(1), 0.38 * lat(1)), "~$\phi$", dark, "left", "middle");
arrow2(d, onSphere(ra(2), linspace(0, lat(2), 200)), dark);
label(d, onSphere(ra(2), lat(2) / 2), "$\delta_\infty$~", dark, "right", "middle");
draw(s * [1 1.6], "-", dark, 1.5);
head(ax(1), s * linspace(1, 1.6, 100), d.toCamera, dark);
label(d, 1.68 * s, "$\hat{\mathbf{s}}$", dark, "left", "middle");
draw(space(linspace(u0, uInf - nu, 100), rp), "-", coral, 4);
draw(space(u0, linspace(1, rp, 2)), ":", dark, 0.75);
on = ahead <= 1.75;
h  = space(uInf - nu + v(on), r(on));
draw(h, "-", blue, 2);
head(ax(1), h, d.toCamera, blue);
k = find(ahead > 1.1, 1);
label(d, h(:, k) - [0; 0; 0.14], "~hyperbola", blue, "left", "middle");
axisPoint = space(uInf - nu, rAxis);
draw(axisPoint + s * [0 1.9 - rAxis * cos(nu)], "--", dark, 0.75);
draw(space(uInf - nu, 1) * [rp rAxis], ":", dark, 0.75);
label(d, axisPoint + s * (1.9 - rAxis * cos(nu)) + [0; 0; 0.1], "asymptote", dark, "right", "middle");
point(d, node, 0, dark, "node", [0.06 -0.15], "left");
perigee = space(uInf - nu, rp) + d.toCamera;       % in front of the curves that meet there
plot3(ax(1), perigee(1), perigee(2), perigee(3), "o", MarkerSize=6, MarkerFaceColor=blue, MarkerEdgeColor=dark);
point(d, ra(1), lat(1), coral, "site", [0.06 -0.02], "left");
point(d, ra(2), lat(2), dark, "", [0 0], "left");
label(d, [0; 0; -1.2], "(a) on the sphere and in space", dark, "center", "middle");

% (b) The orbit plane: s to the right, motion counterclockwise.
hold(ax(2), "on");
axis(ax(2), "equal", "off");
at   = @(angle, r) r .* [cos(angle); sin(angle)];
line = @(p, dash, color, width) plot(ax(2), p(1, :), p(2, :), dash, Color=color, LineWidth=width);
name = @(p, words, color, h, v) text(ax(2), p(1), p(2), words, st.text{:}, Color=color, ...
    HorizontalAlignment=h, VerticalAlignment=v);
[site, perigee] = deal(-psi, -nu);                 % polar angles, from s
t = linspace(0, 2*pi, 361);
patch(ax(2), cos(t), sin(t), st.globe, EdgeColor=st.gray, LineWidth=0.75);
line(at(t, rp), "-", st.gray, 0.75);
center = at(perigee, rAxis);
xEnd = 3.3;
on = ahead <= xEnd - 0.15;
h = at(perigee + v(on), r(on));
line([center, [xEnd; center(2)]], "--", dark, 0.75);
line([[0; 0], 1.15 * center], ":", dark, 0.75);
line([[0; 0], at(site, rp)], ":", dark, 0.75);
line(at(linspace(site, perigee, 100), rp), "-", coral, 4);
line(h, "-", blue, 2);
head(ax(2), h, [0; 0; 1], blue);
line([[0; 0], [2.2; 0]], "-", dark, 1.5);
head(ax(2), [linspace(0, 2.2, 100); zeros(1, 100)], [0; 0; 1], dark);
sweep(site, 0.36, "$\psi$", coral, 0.5);
sweep(perigee, 0.68, "$\nu_\infty$", dark, 0.5);
marker = @(p, color) plot(ax(2), p(1), p(2), "o", MarkerSize=6, MarkerFaceColor=color, MarkerEdgeColor=dark);
marker(at(site, rp), coral);
marker(at(perigee, rp), blue);
plot(ax(2), 0, 0, ".", Color=dark, MarkerSize=10);
name([2.28; 0], "$\hat{\mathbf{s}}$", dark, "left", "middle");
name(at(site, rp) + [-0.1; 0.05], "above the site", dark, "right", "middle");
name(at((site + perigee) / 2, rp + 0.1), "coast, $\psi - \nu_\infty$", coral, "right", "top");
name(1.17 * center, ["perigee:" "departure burn"], dark, "center", "top");
name([xEnd; center(2) - 0.06], "asymptote", dark, "right", "top");
name([2.5; h(2, find(h(1, :) > 2.5, 1)) + 0.06], "hyperbola", blue, "center", "bottom");
name(at(deg2rad(55), rp + 0.06), "parking orbit", dark, "left", "bottom");
name(at(deg2rad(90), 0.55), "Earth", dark, "center", "middle");
set(ax(2), XLim=[-2.3 3.4], YLim=[-3.6 1.8]);
name([0.5; -3.5], "(b) in the orbit plane", dark, "center", "middle");

    function sweep(from, r, words, color, where)
    % Angle at the Earth's center, from a polar angle to s, at radius r.
    p = at(linspace(from, 0, 400), r);
    line(p, "-", color, 1.5);
    head(ax(2), p, [0; 0; 1], color);
    name(at(from * (1 - where), r + 0.15), words, color, "center", "middle");
    end
end

function head(ax, p, normal, color)
% Flat arrowhead at the end of the curve p, at right angles to normal.
p(end+1:3, :) = 0;                                 % points of the orbit plane: z = 0
tip  = p(:, end);
base = p(:, find(vecnorm(p - tip) > 0.09, 1, "last"));
w = 0.35 * cross(normal, tip - base);
V = [tip, base + w, base - w];
patch(ax, V(1, :), V(2, :), V(3, :), color, EdgeColor="none", Clipping="off");
end
