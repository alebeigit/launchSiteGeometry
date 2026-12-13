function [lon, lat] = coastlines()
%COASTLINES Coastlines as NaN-separated polylines (rad), from base MATLAB's topo.mat.
%
% topo.mat holds elevations [m] on a 1-degree grid: row r is centered on
% latitude r - 90.5 deg (row 1 is Antarctica), column c on longitude
% c - 0.5 deg. The coastline is the zero-elevation contour. Column 1 is
% repeated at 360.5 deg so that lines cross the Greenwich meridian.

topo = load("topo.mat", "topo").topo;
c = contourc([0.5:359.5, 360.5], -89.5:89.5, topo(:, [1:end, 1]), [0 0]);

% contourc stores each line as a header column [level; number of points]
% followed by its points.
[lon, lat] = deal([]);
k = 1;
while k < size(c, 2)
    n = c(2, k);
    lon = [lon, c(1, k+1:k+n), NaN]; %#ok<AGROW>
    lat = [lat, c(2, k+1:k+n), NaN]; %#ok<AGROW>
    k = k + n + 1;
end
lon = deg2rad(lon);
lat = deg2rad(lat);
end
