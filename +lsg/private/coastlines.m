function [lon, lat] = coastlines()
%COASTLINES Coastlines as NaN-separated polylines (rad), from data/coastlines.json.
%
% Natural Earth's 1:110m coastline (public domain), stored in degrees as
% one polyline per entry. Read once per MATLAB session.

persistent cache
if isempty(cache)
    file = fullfile(fileparts(fileparts(fileparts(mfilename("fullpath")))), "data", "coastlines.json");
    lines = jsondecode(fileread(file)).lines;
    lon = arrayfun(@(l) [l.lon(:).', NaN], lines, UniformOutput=false);
    lat = arrayfun(@(l) [l.lat(:).', NaN], lines, UniformOutput=false);
    cache = deg2rad([[lon{:}]; [lat{:}]]);
end
lon = cache(1, :);
lat = cache(2, :);
end
