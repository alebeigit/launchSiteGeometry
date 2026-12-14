function [gain, azRel, vRel] = rotationGain(lat, az, v, vEq)
%ROTATIONGAIN Speed saved thanks to the Earth's rotation, and Earth-fixed azimuth.
%
%   [gain, azRel, vRel] = lsg.rotationGain(lat, az, v, vEq)
%
% INPUT (arrays of compatible sizes)
%   lat    latitude of the launch site                             [rad]
%   az     azimuth of the inertial velocity at injection           [rad]
%   v      inertial speed at injection, horizontal                 [km/s]
%   vEq    speed of the Earth's surface at the equator, omega*R    [km/s]
%
% OUTPUT
%   gain   v - vRel: speed the launch vehicle does not have to supply
%          because the site already moves East                    [km/s]
%   azRel  Earth-fixed azimuth: that of the velocity relative to the
%          rotating Earth, the direction actually flown,
%          in [0, 2*pi)                                            [rad]
%   vRel   speed relative to the rotating Earth                    [km/s]
%
% The site moves East at vEq*cos(lat). Subtracting this velocity from the
% injection velocity, with components East v*sin(az) and North v*cos(az),
% and using cos(lat)*sin(az) = cos(inc):
%
%       vRel^2 = v^2 - 2*v*vEq*cos(inc) + vEq^2*cos(lat)^2
%
% To first order in vEq/v, gain = vEq*cos(inc): it depends on the
% inclination only, not on the latitude. The second-order term is
% -vEq^2*cos(lat)^2*cos(az)^2/(2*v): zero for launches due East or due West,
% where the linear value is exact, and at most about 14 m/s for a
% low orbit (polar launch from the equator). Westward launches
% (cos(inc) < 0) have a negative gain.
%
% Gravity and drag losses are not included, and, as in the sources, the
% site velocity is subtracted as if injection took place above the site.
%
% SOURCE
%   Larson & Wertz (1999), Eqs. (6-42c) and (6-45), pp. 154-155: the
%   Earth-fixed azimuth differs from the inertial one by gamma, with
%   tan(gamma) = vEq*cos(lat)*cos(az) / (v - vEq*cos(inc)) and
%   azRel = az - gamma; Vallado (2013), Eqs. (6-14)-(6-15), p. 339 (the
%   site's velocity).
%
% EXAMPLE
%   sys = lsg.loadSites();
%   vEq = sys.earth.omega * sys.earth.radius;                   % 0.4651 km/s
%   [g, azR] = lsg.rotationGain(deg2rad(28.5), deg2rad(90), 7.8, vEq)

east  = v .* sin(az) - vEq .* cos(lat);    % Earth-relative velocity, East
north = v .* cos(az);                      % Earth-relative velocity, North
vRel  = hypot(east, north);
azRel = mod(atan2(east, north), 2*pi);
gain  = v - vRel;
end
