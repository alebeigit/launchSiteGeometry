function file = animateAzimuth(sys, site, file, opts)
%ANIMATEAZIMUTH Animated GIF: the launch azimuth sweeps a full turn.
%
%   file = lsg.animateAzimuth(sys, site, file)
%   file = lsg.animateAzimuth(..., Azimuths=..., View=..., Size=..., DelayTime=...)
%
% INPUT
%   sys        anything lsg.loadSites accepts, or its output
%   site       name of the launch site
%   file       GIF file to write (overwritten)
%   Azimuths   inertial azimuths of the frames [rad] (default 0:5:355 deg)
%   View       camera azimuth and elevation of the globe [deg] (default:
%              40 deg West of the site and 20 deg north of its latitude,
%              so that z and the arc i stay in front of the globe)
%   Size       width and height of the frames [px] (default [1650 840]);
%              the layout is made for the default, and smaller frames may
%              crowd the panels
%   DelayTime  time per frame [s] (default 0.12)
%
% OUTPUT
%   file       the file written
%
% EACH FRAME
%   left    lsg.plotGlobe for one azimuth, from a fixed camera: the orbit
%           plane turns about the site's vertical r, its normal h turns in
%           the horizontal plane of the site, and i is the angle from z to h;
%           shaded in that plane, the site's range-safety sector, the
%           azimuths of the band on the right
%   right   i against Az for the site, cos i = cos(lat) sin(Az) (as
%           lsg.plotAzimuthCurves); shaded, the site's range-safety sector
%           (lsg.loadSites), over which the curve is thick: the
%           inclinations a launch within range safety reaches; dotted, the
%           bounds |lat| and 180 deg - |lat|; the dot is the current frame
%
% Watch for: i never drops below |lat| (at Az = 90 deg, where h comes
% closest to z) nor rises above 180 deg - |lat| (Az = 270 deg); Az and
% 180 deg - Az give the same plane tilt; due North and South give i = 90.
%
% Each frame is drawn at twice its size and averaged down, which smooths
% the edges; one palette of 256 colors, white and 255 taken from the
% other pixels of a sample of frames, serves every frame, so that flat
% areas do not flicker.
%
% DEPENDENCY
%   plotAngleArc3d on the MATLAB path, as for lsg.plotGlobe.
%
% EXAMPLE
%   lsg.animateAzimuth(lsg.loadSites(), "Cape Canaveral", "azimuth_sweep.gif");

arguments
    sys
    site (1,1) string
    file (1,1) string
    opts.Azimuths (1,:) double {mustBeReal, mustBeNonempty} = deg2rad(0:5:355)
    opts.View (1,2) double = [NaN NaN]
    opts.Size (1,2) double {mustBeInteger, mustBePositive} = [1650 840]
    opts.DelayTime (1,1) double {mustBeNonnegative} = 0.12
end

sys = lsg.loadSites(sys);
s   = sys.sites(site, :);
st  = style();
deg = @rad2deg;
if any(isnan(opts.View))
    opts.View = [deg(s.lon) + 90 - 40, deg(s.lat) + 20];
end

% The layout is that of a figure 1.5 times smaller than the frames.
pos = round(opts.Size / 1.5);
dpi = ceil(2 * 96 * max(opts.Size ./ pos));        % twice the frame size
fig = figure(Visible="off", Position=[0 0 pos], Color="w");
cleanup = onCleanup(@() close(fig));
% Axes placed by hand: in a tiled layout the globe would shrink with the
% labels and the legend of the right panel.
axG = axes(fig, Position=[0 0 0.56 1]);
axC = axes(fig, OuterPosition=[0.56 0.02 0.43 0.96]);

% Right panel: drawn once; only the dot and the title change.
styleAxes(axC);
az  = linspace(0, 2*pi, 721);
inc = deg(lsg.inclination(s.lat, az));
h = gobjects(0);
words = strings(0);
if ~isnan(s.azMin)
    in = inSector(az, s.azMin, s.azMax);
    edges = diff([false in false]);                % runs of the sector (two if it wraps)
    for run = [find(edges == 1); find(edges == -1) - 1]
        x = deg(az(run.'));
        % Opaque tint: a translucent one would not survive the 256 colors.
        band = patch(axC, x([1 2 2 1]), [0 0 180 180], 0.55 * st.teal(1, :) + 0.45, EdgeColor="none");
    end
    safe = inc;
    safe(~in) = NaN;
    h = [band, plot(axC, deg(az), safe, Color=st.teal(4, :), LineWidth=3)];
    words = ["range-safety sector", "inclinations within it"];
end
h = [plot(axC, deg(az), inc, Color=st.ink, LineWidth=1), h, ...
     yline(axC, deg([abs(s.lat), pi - abs(s.lat)]), ":", Color=st.ink, LineWidth=1).'];
h(end) = [];                                       % one legend entry for both bounds
dot = plot(axC, NaN, NaN, "o", MarkerSize=8, MarkerFaceColor=st.accent, MarkerEdgeColor=st.ink);
legend(axC, [h dot], ["$\cos i = \cos\phi\,\sin\mathrm{Az}$", words, ...
    "bounds $|\phi|$ and $180^\circ - |\phi|$", "current azimuth"], st.small{:}, ...
    Location="southoutside", NumColumns=2, Box="off", TextColor=st.ink);
xlim(axC, [0 360]);  xticks(axC, 0:45:360);
ylim(axC, [0 180]);  yticks(axC, 0:30:180);
xlabel(axC, "inertial launch azimuth $\mathrm{Az}$ [deg]", st.text{:}, Color=st.ink);
ylabel(axC, "inclination $i$ [deg]", st.text{:}, Color=st.ink);

% The sector on the globe: a wedge in the site's horizontal plane, from
% azMin clockwise to azMax, in the tint of the band.
[E, N, U] = lsg.topocentricFrame(s.lat, s.lon);
if ~isnan(s.azMin)
    t = s.azMin + linspace(0, sectorWidth(s.azMin, s.azMax), 90);
    wedge = U + 0.45 * (E * sin(t) + N * cos(t));
    wedge = [U wedge];
end

% Palette: white, for the background, and 255 colors from the other
% pixels of a sample of frames; then every frame.
sample = opts.Azimuths(1:ceil(end/8):end);
px = reshape(cell2mat(arrayfun(@drawFrame, sample, UniformOutput=false).'), [], 1, 3);
px = px(any(px < 255, 3), 1, :);
[~, map] = rgb2ind(px, 255, "nodither");
map = [map; 1 1 1];
% One call writes every frame: appending frame by frame, imwrite maps the
% colors to the palette again, and white falls on a nearby entry.
frames = zeros([flip(opts.Size) 1 numel(opts.Azimuths)], "uint8");
for k = 1:numel(opts.Azimuths)
    rgb = drawFrame(opts.Azimuths(k));
    img = rgb2ind(rgb, map, "nodither");
    img(all(rgb == 255, 3)) = height(map) - 1;      % white exactly (rgb2ind bins colors)
    frames(:, :, 1, k) = img;
end
imwrite(frames, map, file, "gif", LoopCount=Inf, DelayTime=opts.DelayTime);

    function img = drawFrame(a)
        % The frame for azimuth a, as an RGB image of opts.Size.
        incA = lsg.inclination(s.lat, a);
        cla(axG);
        lsg.plotGlobe(sys, site, a, Axes=axG, View=opts.View);
        % The title names the site; on the globe its name would meet the
        % velocity arrow of westward launches.
        delete(findall(axG, "Type", "text", "String", site));
        if ~isnan(s.azMin)
            patch(axG, wedge(1, :), wedge(2, :), wedge(3, :), st.teal(1, :), FaceAlpha=0.55, ...
                EdgeColor=st.teal(4, :), LineWidth=0.75, Tag="sector");
        end
        % Same camera in every frame: the arrows move the data bounds, which
        % would move the automatic camera target.
        set(axG, XLim=[-2 2], YLim=[-2 2], ZLim=[-2 2], CameraTarget=[0 0 0]);
        camva(axG, 2 * atand(1.75 / norm(axG.CameraPosition)));     % z and h arrows just fit
        set(dot, XData=deg(mod(a, 2*pi)), YData=deg(incA));
        title(axC, sprintf("%s, $\\phi = %.1f^\\circ$: \\quad $\\mathrm{Az} = %.0f^\\circ$, \\ $i = %.1f^\\circ$", ...
            site, deg(s.lat), deg(mod(a, 2*pi)), deg(incA)), st.text{:}, Color=st.ink, FontWeight="normal");
        img = print(fig, "-RGBImage", "-r" + dpi);
        % Average 2-by-2 blocks of pixels, then trim to the frame size.
        img = double(img(1:2*opts.Size(2), 1:2*opts.Size(1), :));
        img = uint8((img(1:2:end, 1:2:end, :) + img(2:2:end, 1:2:end, :) + ...
                     img(1:2:end, 2:2:end, :) + img(2:2:end, 2:2:end, :)) / 4);
    end
end
