%% Export the cover of the README and the notebook
% Draws the cover in two layouts and saves them to the images folder:
% cover.png, portrait 4:5 (README and notebook), and cover_landscape.png,
% 2:1 (the repository's social preview on GitHub). Needs plotAngleArc3d on
% the path (see README.md). Run from anywhere.

root = fileparts(fileparts(mfilename("fullpath")));
addpath(root);
imageFolder = fullfile(root, "images");
if ~isfolder(imageFolder)
    mkdir(imageFolder);
end
sys = lsg.loadSites();
globe = globeImage(sys);
drawCover(globe, [1080 1350], fullfile(imageFolder, "cover.png"));
drawCover(globe, [1280 640], fullfile(imageFolder, "cover_landscape.png"));

function G = globeImage(sys)
% The globe of the README (Cape Canaveral, azimuth 45 deg), drawn at its
% design size and cropped tight, as an RGB image.
fig = figure(Visible="off", Position=[0 0 640 560], Color="w");
lsg.plotGlobe(sys, "Cape Canaveral", deg2rad(45), Axes=axes(fig));
file = tempname + ".png";
exportgraphics(fig, file, Resolution=420);
close(fig);
G = imread(file);
delete(file);
end

function drawCover(G, sz, file)
% The cover on a canvas of sz = [width height] px, saved at twice that size.
ink = [0.13 0.16 0.20];
gray = [0.55 0.58 0.62];
teal = [42 103 136] / 255;
% The sections of the notebook, in order.
items = ["Inclination, latitude and azimuth"
         "No orbit below the site's latitude"
         "The two launch azimuths of an orbit"
         "Which site reaches which orbit"
         "The speed gained from the Earth's rotation"
         "Range safety and ground tracks"
         "Daily launch windows"
         "The cost of a plane change"
         "Interplanetary launch windows"];
fig = figure(Visible="off", Units="pixels", Position=[0 0 sz], Color="w");
T = axes(fig, Position=[0 0 1 1], Visible="off", XLim=[0 1], YLim=[0 1]);
tx = @(x, y, s, fs, varargin) text(T, x, y, s, "Interpreter", "latex", ...
    "FontSize", fs, "Color", ink, varargin{:});
rule = @(x, y) line(T, x, [y y], Color=gray, LineWidth=1.2);
aspect = sz(1) / sz(2) * size(G, 1) / size(G, 2);       % globe height/width in normalized units
if sz(2) > sz(1)                                        % portrait
    tx(0.5, 0.925, "Launch Site Geometry", 68, HorizontalAlignment="center");
    tx(0.5, 0.868, "From latitude and azimuth to the orbits a site can reach", 25, HorizontalAlignment="center");
    rule([0.12 0.88], 0.842);
    gh = 0.385;
    globeAxes = [0.5 - gh/aspect/2, 0.432, gh/aspect, gh];
    tx(0.5, 0.378, "$\cos i = \cos\phi\,\sin \mathrm{Az}$", 44, HorizontalAlignment="center");
    rule([0.12 0.30], 0.325);
    rule([0.70 0.88], 0.325);
    tx(0.5, 0.325, "Inside these notes", 28, HorizontalAlignment="center");
    for k = 1:numel(items)
        y = 0.285 - (k - 1) * 0.0243;
        tx(0.24, y, sprintf("%02d", k), 21, Color=gray);
        tx(0.30, y, items(k), 23);
    end
    rule([0.12 0.88], 0.064);
    tx(0.5, 0.040, "Open-source MATLAB codebase and lecture notes, with data for 22 launch sites", 17, HorizontalAlignment="center");
    tx(0.5, 0.017, "github.com/alebeigit/launchSiteGeometry", 18, HorizontalAlignment="center", Color=teal);
else                                                    % landscape
    tx(0.06, 0.875, "Launch Site Geometry", 44);
    tx(0.06, 0.785, "From latitude and azimuth to the orbits a site can reach", 15.5);
    line(T, [0.06 0.511], [0.735 0.735], Color=gray, LineWidth=2.5);  % survives the shrinking to a link card
    tx(0.06, 0.64, "$\cos i = \cos\phi\,\sin \mathrm{Az}$", 30);
    for k = 1:numel(items)
        y = 0.525 - (k - 1) * 0.0475;
        tx(0.06, y, sprintf("%02d", k), 13.5, Color=gray);
        tx(0.105, y, items(k), 15);
    end
    tx(0.06, 0.06, "github.com/alebeigit/launchSiteGeometry", 14, Color=teal);
    gh = 0.88;
    globeAxes = [0.775 - gh/aspect/2, 0.06, gh/aspect, gh];
end
ax = axes(fig, Position=globeAxes);
image(ax, G);
axis(ax, "image", "off");
set(fig, InvertHardcopy="off", PaperUnits="inches", PaperPositionMode="manual", ...
    PaperPosition=[0 0 sz] / 96, PaperSize=sz / 96);
print(fig, file, "-dpng", "-r192");
close(fig);
[~, name, ext] = fileparts(file);
fprintf("saved images/%s%s\n", name, ext);
end
