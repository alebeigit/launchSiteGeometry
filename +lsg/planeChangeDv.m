function dv = planeChangeDv(v1, v2, dInc)
%PLANECHANGEDV Single impulse that changes speed and orbit plane together.
%
%   dv = lsg.planeChangeDv(v1, v2, dInc)
%
% INPUT (arrays of compatible sizes)
%   v1     speed before the impulse                      [km/s]
%   v2     speed after the impulse                       [km/s]
%   dInc   angle between the two velocity vectors; for an impulse at a
%          node of horizontal velocities, the change of inclination [rad]
%
% OUTPUT
%   dv     magnitude of the impulse                      [km/s]
%
%       dv^2 = v1^2 + v2^2 - 2*v1*v2*cos(dInc)
%
% With v1 = v2 = v this is a pure plane change, dv = 2*v*sin(dInc/2). The
% impulse is cheapest where the speed is lowest: at apoapsis, which is why
% a geostationary transfer orbit is circularized and made equatorial at
% once at its apogee, placed on the line of nodes.
%
% IMPLEMENTATION NOTE
%   Evaluated as (v1 - v2)^2 + 4*v1*v2*sin(dInc/2)^2, the same quantity
%   without the cancellation of 1 - cos(dInc) at small angles.
%
% SOURCE
%   Curtis (2005), Eq. (6.21), p. 291; Prussing & Conway (1993), Eq. (6.24),
%   p. 112; Tortora & Palli (2019), Sec. 3.8, pp. 72-73 (GTO).
%
% EXAMPLE
%   lsg.planeChangeDv(1.6, 3.07, deg2rad(28.5))    % GTO apogee to GEO, ~1.8 km/s

dv = sqrt((v1 - v2).^2 + 4 .* v1 .* v2 .* sin(dInc ./ 2).^2);
end
