function [lat, lon] = groundTrack(lat0, lon0, az, t, n, omega)
%GROUNDTRACK Ground track of a circular orbit entered above a site.
%
%   [lat, lon] = lsg.groundTrack(lat0, lon0, az, t, n, omega)
%
% INPUT
%   lat0, lon0  latitude and longitude of the injection point       [rad]
%   az          inertial azimuth of the velocity at injection       [rad]
%   t           times after injection, array                          [s]
%   n           mean motion of the orbit, sqrt(mu/r^3)            [rad/s]
%   omega       rotation rate of the Earth (0: non-rotating)      [rad/s]
%
% OUTPUT
%   lat, lon    ground track at the times t; lon in [-pi, pi)       [rad]
%
% The satellite moves along the orbit plane with argument of latitude
% u = u0 + n*t, where u0 and the angle lam0 from the node to the site
% come from lsg.siteInPlane. On the orbit plane,
%
%       sin(lat) = sin(i) sin(u),    lam = atan2(cos(i) sin(u), cos(u)),
%
% with lam measured along the equator from the ascending node. The
% Earth turns by omega*t meanwhile, so the track drifts West:
%
%       lon = lon0 + (lam - lam0) - omega*t.
%
% With omega = 0 the track is the great circle of lsg.plotGlobe, along
% which cos(lat) sin(az) keeps its value (Clairaut's relation).
%
% An equatorial orbit has no node: u and lam are then counted from the
% site, and the formulas still hold (lam = u for i = 0, -u for i = pi).
%
% SOURCE
%   Wakker (2015), Eqs. (16.5)-(16.7), p. 382 (i, u and lam from the
%   injection point); Curtis (2005), Sec. 6.9, p. 297 and Fig. 6.31 (the
%   westward drift of the track).
%
% EXAMPLE
%   sys = lsg.loadSites();  e = sys.earth;  n = sqrt(e.mu / (e.radius + 200)^3);
%   [la, lo] = lsg.groundTrack(deg2rad(28.5), deg2rad(-80.6), deg2rad(90), 0:60:5400, n, e.omega);
%   plot(rad2deg(lo), rad2deg(la), ".")

inc = lsg.inclination(lat0, az);
[u0, lam0] = lsg.siteInPlane(lat0, az);
u0(isnan(u0)) = 0;                   % equatorial orbit: count from the site
lam0(isnan(lam0)) = 0;

u   = u0 + n .* t;
lat = asin(sin(inc) .* sin(u));
lam = atan2(cos(inc) .* sin(u), cos(u));
lon = mod(lon0 + lam - lam0 - omega .* t + pi, 2*pi) - pi;
end
