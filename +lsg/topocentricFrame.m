function [E, N, U] = topocentricFrame(lat, lon)
%TOPOCENTRICFRAME East, North and Up unit vectors at points on a sphere.
%
%   [E, N, U] = lsg.topocentricFrame(lat, lon)
%
% INPUT (vectors of the same length n; a scalar is used at every point)
%   lat   latitude                                              [rad]
%   lon   longitude, or right ascension for an inertial frame   [rad]
%
% OUTPUT (3-by-n, one column per point, in the frame where lon is measured)
%   E     East: tangent to the parallel
%   N     North: tangent to the meridian, toward the north pole
%   U     Up: along the radius (local vertical on a sphere)
%
% E, N, U is a right-handed triad (E x N = U). In it the polar axis is
% (0, cos(lat), sin(lat)), and a horizontal velocity of azimuth az is
% (sin(az), cos(az), 0).
%
% SOURCE
%   Tortora & Palli (2019), Sec. 3.7, Eqs. (229)-(232), pp. 70-72.
%
% EXAMPLE
%   [E, N, U] = lsg.topocentricFrame(deg2rad(45), 0);
%   cross(E, N) - U                                  % zero

lat = reshape(lat, 1, []);
lon = reshape(lon, 1, []);
lat = lat + zeros(size(lon));
lon = lon + zeros(size(lat));

E = [-sin(lon);             cos(lon);             zeros(size(lon))];
N = [-sin(lat).*cos(lon);  -sin(lat).*sin(lon);   cos(lat)];
U = [ cos(lat).*cos(lon);   cos(lat).*sin(lon);   sin(lat)];
end
