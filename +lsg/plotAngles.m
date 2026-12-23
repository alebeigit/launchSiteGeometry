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

[globe, meridian, along, arrow2, angleAt, point, label, onSphere] = sphereTools();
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
