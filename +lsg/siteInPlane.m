function [u, raU] = siteInPlane(lat, az)
%SITEINPLANE Position of the launch site in the orbit plane.
%
%   [u, raU] = lsg.siteInPlane(lat, az)
%
% INPUT (arrays of compatible sizes)
%   lat    latitude of the launch (or injection) point          [rad]
%   az     azimuth of the horizontal inertial velocity          [rad]
%
% OUTPUT
%   u      argument of latitude of the site: angle in the orbit plane from
%          the ascending node to the site, in (-pi, pi]          [rad]
%   raU    right ascension of the site minus the right ascension of the
%          ascending node, in (-pi, pi]                          [rad]
%
%       u   = atan2(sin(lat), cos(lat)*cos(az))
%       raU = atan2(sin(lat)*sin(az), cos(az))
%           = atan2(cos(inc)*sin(u), cos(u))
%
% raU is an inertial angle, not a longitude: neither of its ends turns with
% the Earth. The longitude of the site is raan + raU minus the sidereal time.
%
% Both angles follow from the right spherical triangle with vertices at
% the ascending node, the site and the foot of the site's meridian on the
% equator. The sine and the cosine of each angle are known separately, so
% atan2 gives the angle without ambiguity for every azimuth: prograde or
% retrograde orbit, ascending or descending pass. The single-equation
% forms cos(raU) = cos(az)/sin(inc) leave two candidates and need a
% quadrant rule for each case.
%
% Launch window: the node of the orbit is at right ascension
% Omega = (right ascension of the site) - raU at the moment of launch.
%
% Equatorial orbits (inc within about 1e-6 rad of 0 or pi) have no
% ascending node: u and raU are NaN there.
%
% SOURCE
%   Wakker (2015), Eqs. (16.6)-(16.7), p. 382, multiplied by sin(inc) > 0.
%   Single-equation forms: Vallado (2013), Eqs. (6-13) and (6-16),
%   pp. 338-339; Larson & Wertz (1999), Eqs. (6-43)-(6-44), p. 154.
%
% EXAMPLE
%   [u, raU] = lsg.siteInPlane(deg2rad(28.5), deg2rad(90));
%   rad2deg([u raU])                         % 90 90: site at the vertex

u    = atan2(sin(lat), cos(lat) .* cos(az));
raU = atan2(sin(lat) .* sin(az), cos(az));

equatorial = 1 - abs(cos(lat) .* sin(az)) < 1e-12;     % |cos(inc)| = 1: no node
u(equatorial)    = NaN;
raU(equatorial) = NaN;
end
