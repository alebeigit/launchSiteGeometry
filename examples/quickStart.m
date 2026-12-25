%% Quick start
% The calls of the Quick start section of README.md, ready to run: also the
% script that the "Open in MATLAB Online" button opens. Run from anywhere.

root = fileparts(fileparts(mfilename("fullpath")));
addpath(root);

% plotAngleArc3d draws the angle arcs of the globe. Use the one on the path
% or the clone beside this repository; if there is none, download version
% 2.2.0 to the temporary folder, for this session.
if exist("plotAngleArc3d", "file") ~= 2
    folder = fullfile(fileparts(root), "plotAngleArc3d");
    if ~isfolder(folder)
        commit = "59ff59c6eff2e1d463f8a427cadce1136f322b9c";   % 2.2.0
        folder = fullfile(tempdir, "plotAngleArc3d-" + commit);
        if ~isfolder(folder)
            unzip("https://github.com/alebeigit/plotAngleArc3d/archive/" + commit + ".zip", tempdir);
        end
    end
    addpath(folder);
end

%% Earth constants and 22 launch sites
sys  = lsg.loadSites();
cape = sys.sites("Cape Canaveral", :);

%% Inclination from latitude and azimuth, and the inverse [deg]
inc = rad2deg(lsg.inclination(cape.lat, deg2rad(45)))
[azAsc, azDesc] = lsg.launchAzimuth(cape.lat, deg2rad(51.6));
azimuths = rad2deg([azAsc azDesc])

%% Inclinations each site reaches, without and with its range-safety sector [deg]
r = lsg.inclinationRange(sys, ["Kourou" "Cape Canaveral" "Vandenberg"]);
r.Variables = rad2deg(r.Variables)

%% Speed gained from the Earth's rotation on a 200 km orbit [m/s], and Earth-fixed azimuth [deg]
e = sys.earth;
[gain, azRel] = lsg.rotationGain(cape.lat, azAsc, sqrt(e.mu/(e.radius + 200)), e.omega*e.radius);
gainAndAzimuth = [1000*gain rad2deg(azRel)]

%% Launch windows from Baikonur into i = 51.6 deg, node at 120 deg, on one day
w = lsg.launchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13))

%% Figures
figure;  lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45));
figure;  lsg.plotReachMap(sys);
