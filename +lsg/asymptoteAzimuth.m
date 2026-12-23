function [az, arc] = asymptoteAzimuth(lat, dec, ra)
%ASYMPTOTEAZIMUTH Launch azimuth whose orbit plane contains a departure asymptote.
%
%   [az, arc] = lsg.asymptoteAzimuth(lat, dec, ra)
%
% INPUT (arrays of compatible sizes)
%   lat    latitude of the launch site                             [rad]
%   dec    declination of the departure asymptote                  [rad]
%   ra     right ascension of the site minus that of the asymptote;
%          it grows as the Earth turns                             [rad]
%
% OUTPUT
%   az     launch azimuth toward the asymptote, in [0, 2*pi)       [rad]
%   arc    arc from the site to the asymptote in the direction of
%          flight, in [0, pi]                                      [rad]
%
% The site and the asymptote lie on one great circle, which can be flown in
% two directions. These are the azimuth and the arc of the short way; the
% long way, with the asymptote behind, has azimuth az + pi and arc 2*pi - arc.
%
%       az = atan2(-cos(dec)*sin(ra), cos(lat)*sin(dec) - sin(lat)*cos(dec)*cos(ra))
%
% The two arguments are the East and North components of the direction of
% the asymptote at the site, and its Up component is cos(arc): az is the
% azimuth at which a star in the direction of the asymptote is seen.
%
% If the asymptote is at the zenith or at the nadir of the site, every
% plane through the site contains it, and az is arbitrary.
%
% SOURCE
%   Sergeyevsky, Snyder & Cunniff (1983), Eqs. (9), (17), pp. 9-11, with
%   their alpha_inf - alpha_L = -ra; atan2 replaces their quadrant rules.
%
% EXAMPLE
%   [az, arc] = lsg.asymptoteAzimuth(deg2rad(28.5), 0, deg2rad(-90));
%   rad2deg([az arc])                % 90 90: due East, a quarter turn away

east  = -cos(dec) .* sin(ra);
north = cos(lat) .* sin(dec) - sin(lat) .* cos(dec) .* cos(ra);
up    = sin(lat) .* sin(dec) + cos(lat) .* cos(dec) .* cos(ra);
az  = mod(atan2(east, north), 2*pi);
arc = atan2(hypot(east, north), up);
end
