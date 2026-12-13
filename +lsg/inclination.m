function inc = inclination(lat, az)
%INCLINATION Orbit inclination from launch latitude and launch azimuth.
%
%   inc = lsg.inclination(lat, az)
%
% INPUT (arrays of compatible sizes)
%   lat   latitude of the launch (or injection) point             [rad]
%   az    azimuth of the horizontal inertial velocity, measured
%         clockwise from North (pi/2 = due East)                  [rad]
%
% OUTPUT
%   inc   inclination of the orbit, 0 to pi                       [rad]
%
%       cos(inc) = cos(lat) * sin(az)
%
% The flight-path angle does not enter: a radial velocity component adds
% nothing to the angular momentum r x v, so the orbit plane depends only on
% the position and the azimuth of the horizontal velocity.
%
% Along the ground track of the orbit (non-rotating Earth) cos(lat)*sin(az)
% stays constant: this is Clairaut's relation for a great circle. At the
% highest latitude of the track the motion is due East (az = pi/2) for a
% prograde orbit, so that latitude equals inc, and due West (az = 3*pi/2)
% for a retrograde one, where it equals pi - inc. Hence |lat| <= inc <=
% pi - |lat|.
%
% SOURCE
%   Tortora & Palli, Dispense di Fondamenti di Meccanica Orbitale (2019),
%   Eq. (233), p. 72; Bate, Mueller & White (1971), Eq. (2.15-1), p. 142;
%   Battin (1999), Eq. (11.30), p. 538; Curtis (2005), Eq. (6.24), p. 295;
%   Vallado (2013), Eq. (6-11), p. 338; Wakker (2015), Eq. (16.5), p. 382,
%   where the injection point and any flight-path angle are considered.
%
% EXAMPLE
%   rad2deg(lsg.inclination(deg2rad(28.5), deg2rad(90)))   % 28.5: due East

inc = acos(cos(lat) .* sin(az));
end
