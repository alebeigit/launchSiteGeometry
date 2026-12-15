function [azAsc, azDesc, feasible] = launchAzimuth(lat, inc)
%LAUNCHAZIMUTH Launch azimuths that give an orbit of chosen inclination.
%
%   [azAsc, azDesc, feasible] = lsg.launchAzimuth(lat, inc)
%
% INPUT (arrays of compatible sizes)
%   lat       latitude of the launch site, strictly between -pi/2 and pi/2 [rad]
%   inc       inclination of the target orbit, 0 to pi                    [rad]
%
% OUTPUT
%   azAsc     azimuth with the site on the ascending (northbound) pass of
%             the ground track: cos(azAsc) >= 0. In [0, pi/2] or
%             [3*pi/2, 2*pi), the latter for retrograde orbits         [rad]
%   azDesc    azimuth with the site on the descending (southbound) pass:
%             azDesc = pi - azAsc, in [pi/2, 3*pi/2]                    [rad]
%   feasible  true where |lat| <= inc <= pi - |lat|; elsewhere the site
%             never lies under the orbit and both azimuths are NaN
%
%       sin(az) = cos(inc) / cos(lat)
%
% The two azimuths coincide (pi/2 or 3*pi/2) at the limits inc = |lat| and
% inc = pi - |lat|: the site is then at the highest latitude of the track.
% A ratio that exceeds 1 in magnitude by less than 1e-12 is treated as 1,
% so that inc = |lat| computed in degrees is still feasible.
%
% At a pole the azimuth is undefined (every direction is South or North)
% and the function raises an error.
%
% SOURCE
%   Vallado (2013), Eq. (6-12) and the two passes, pp. 338-339;
%   Curtis (2005), Example 6.10, p. 296; Larson & Wertz (1999), Eq. (6-42b).
%
% EXAMPLE
%   [a, d] = lsg.launchAzimuth(deg2rad(34.5), deg2rad(98.43));
%   rad2deg([a d])                              % 349.8 and 190.2, as printed

assert(~any(abs(lat) >= pi/2, "all"), "lsg:launchAzimuth:pole", ...
    "The launch azimuth is undefined at a pole: lat must lie strictly between -pi/2 and pi/2.");

s = cos(inc) ./ cos(lat);
feasible = abs(s) <= 1 + 1e-12;
s = max(min(s, 1), -1);                 % absorb round-off at the limits

azAsc  = mod(asin(s), 2*pi);            % asin in [-pi/2, pi/2]: northbound
azDesc = pi - asin(s);                  % mirror about East-West: southbound
azAsc(~feasible)  = NaN;
azDesc(~feasible) = NaN;
end
