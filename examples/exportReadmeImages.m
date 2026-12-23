%% Export the images shown in README.md
% Draws six figures and two animations and saves them to the images
% folder of the repository, the figures at 200 dpi. Needs plotAngleArc3d on
% the path (see README.md). Run from anywhere; the animations take about
% three minutes.

root = fileparts(fileparts(mfilename("fullpath")));
addpath(root);
imageFolder = fullfile(root, "images");
if ~isfolder(imageFolder)
    mkdir(imageFolder);
end
sys = lsg.loadSites();

fig = figure(Position=[0 0 640 560]);
lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45), Axes=axes(fig));
saveImage(fig, imageFolder, "globe_cape_canaveral.png");

fig = figure(Position=[0 0 1200 600]);
t = tiledlayout(fig, 1, 2, TileSpacing="compact");
lsg.plotGlobe(sys, "Kourou", deg2rad(0:15:345), Axes=nexttile(t));
lsg.plotGlobe(sys, "Baikonur", deg2rad(0:15:345), Axes=nexttile(t));
saveImage(fig, imageFolder, "globes_kourou_baikonur.png");

fig = figure(Position=[0 0 640 600]);
lsg.plotReachMap(sys, Axes=axes(fig));
saveImage(fig, imageFolder, "reach_map.png");

fig = figure(Position=[0 0 760 520]);
lsg.plotRangeSafety(sys, ["Cape Canaveral" "Vandenberg"], Axes=axes(fig));
saveImage(fig, imageFolder, "range_safety.png");

fig = figure(Position=[0 0 1000 460]);
lsg.plotLaunchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13), Parent=fig);
saveImage(fig, imageFolder, "launch_windows_baikonur.png");

ra = deg2rad(13.38526 + 4612.4/3600 * 0.2747);          % from the equinox of J2000 to that of date
fig = figure(Position=[0 0 1000 500]);
lsg.plotInterplanetaryWindows(sys, "Cape Canaveral", ra, deg2rad(5.819545), datetime(2027, 6, 20), Parent=fig);
saveImage(fig, imageFolder, "interplanetary_windows_dragonfly.png");

lsg.animateAzimuth(sys, "Cape Canaveral", fullfile(imageFolder, "azimuth_sweep.gif"));
fprintf("saved images/azimuth_sweep.gif\n");
lsg.animateNormal(sys, "Cape Canaveral", fullfile(imageFolder, "normal_sweep.gif"));
fprintf("saved images/normal_sweep.gif\n");

function saveImage(fig, folder, name)
% Save a figure to the images folder and close it. The axes toolbar would
% be drawn in the image when MATLAB runs without a desktop.
set(findall(fig, "Type", "axes"), Toolbar=[]);
exportgraphics(fig, fullfile(folder, name), Resolution=200);
close(fig);
fprintf("saved images/%s\n", name);
end
