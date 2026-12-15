function sys = loadSites(src)
%LOADSITES Load the Earth constants and a table of launch sites.
%
%   sys = lsg.loadSites()                   data/launch_sites.json
%   sys = lsg.loadSites("my_sites")         a file in the data folder, by name,
%                                           with or without .json
%   sys = lsg.loadSites("path/sites.json")  any JSON file with the same layout
%   sys = lsg.loadSites(s)                  a struct with the same fields
%
% Angles are given in degrees in the file (as published) and returned in
% radians, the unit of every lsg function.
%
% OUTPUT
%   sys.name        name of the data set
%   sys.earth       struct: mu [km^3/s^2], radius [km], omega [rad/s]
%   sys.sites       table with one row per site, rows named after the site:
%                     lat, lon      latitude and longitude           [rad]
%                     azMin, azMax  allowed launch azimuths: the sector runs
%                                   clockwise from azMin to azMax; NaN when
%                                   the source lists no limits; both or
%                                   neither given                   [rad]
%                     fullName, location, note   text (optional)
%   sys.sources     where each number comes from (data files only)
%   sys.angleUnit   "rad". It marks the output: passing it back to
%                   loadSites (as every lsg function does) converts nothing
%
% CUSTOM SITES
%   Copy the file in the data folder and edit it, or build the struct
%   directly; sites may be a struct array or a table, angles in degrees.
%   In a file, a site may leave out the optional fields and its sector.
%
% EXAMPLE
%   sys = lsg.loadSites();
%   lat = sys.sites{"Kourou", "lat"};                    % one value [rad]
%   az  = sys.sites{["Kourou" "Baikonur"], ["azMin" "azMax"]};

arguments
    src = "launch_sites"
end

if isstruct(src)
    sys = src;
else
    file = string(src);
    if ~isfile(file)
        folder = fullfile(fileparts(fileparts(mfilename("fullpath"))), "data");
        file   = fullfile(folder, erase(file, ".json" + textBoundary("end")) + ".json");
        assert(isfile(file), "lsg:loadSites:file", ...
            "No file ""%s"", neither at that path nor in %s.", string(src), folder);
    end
    sys = jsondecode(fileread(file));
end

if iscell(sys.sites)                % sites of a file with different fields
    sys.sites = alignFields(sys.sites);
end
if isstruct(sys.sites)
    sys.sites = struct2table(sys.sites, AsArray=true);
end
assert(istable(sys.sites), "lsg:loadSites:sites", ...
    "sites must be a table or a struct array whose elements all have the same fields.");

required = ["name" "lat" "lon" "azMin" "azMax"];
missing  = setdiff(required, sys.sites.Properties.VariableNames);
assert(isempty(missing), "lsg:loadSites:missingField", "sites is missing: %s.", join(missing, ", "));

% Degrees to radians, unless sys is already loadSites output.
if ~isfield(sys, "angleUnit") || sys.angleUnit ~= "rad"
    for v = ["lat" "lon" "azMin" "azMax"]
        x = sys.sites.(v);
        if iscell(x)          % JSON null (no azimuth limits): empty cell -> NaN
            x(cellfun(@isempty, x)) = {NaN};
            x = cell2mat(x);
        end
        sys.sites.(v) = deg2rad(x);
    end
    sys.angleUnit = "rad";
end

sys.sites.name = string(sys.sites.name);
sys.sites.Properties.RowNames = sys.sites.name;

e = sys.earth;
assert(all([e.mu e.radius e.omega] > 0), "lsg:loadSites:earth", ...
    "earth.mu, earth.radius and earth.omega must be positive.");
assert(all(abs(sys.sites.lat) <= pi/2), "lsg:loadSites:latitude", ...
    "Latitudes must lie between -90 and 90 degrees.");
assert(isequal(isnan(sys.sites.azMin), isnan(sys.sites.azMax)), "lsg:loadSites:sector", ...
    "A range-safety sector needs both azMin and azMax; give neither for a site without one.");
end

function s = alignFields(sites)
% Struct array of the sites in cell array sites, each with every field
% found in any of them; a field a site lacks is empty.
fields = cellfun(@fieldnames, sites, UniformOutput=false);
fields = unique(string(vertcat(fields{:})), "stable");
for k = 1:numel(sites)
    for f = setdiff(fields, fieldnames(sites{k})).'
        sites{k}.(f) = '';
    end
    sites{k} = orderfields(sites{k}, cellstr(fields));
end
s = vertcat(sites{:});
end
