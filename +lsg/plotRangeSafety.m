function ax = plotRangeSafety(sys, names, opts)
%PLOTRANGESAFETY Range-safety sectors and first-revolution ground tracks on a world map.
%
%   ax = lsg.plotRangeSafety(sys)
%   ax = lsg.plotRangeSafety(sys, names, Altitude=..., Axes=...)
%
% INPUT
%   sys       anything lsg.loadSites accepts, or its output
%   names     sites to draw (default: Cape Canaveral, Vandenberg); sites
%             without a safety sector in the data are drawn as a dot only
%   Altitude  altitude of the circular orbit of the tracks [km] (default 200)
%   Axes      axes to draw in (default: current axes)
%
% WHAT IS DRAWN
%   wedges   each site's range-safety sector: the launch azimuths allowed
%            over the sea, drawn out to 15 deg of arc from the site
%   tracks   the ground track of the first revolution for each end of the
%            safety sector (solid: azMin, dashed: azMax), on the rotating
%            Earth; the legend gives the inclination of each, lsg.inclination;
%            arrowheads show the direction of flight
%   dots     full: the site; hollow: the end of its two tracks, West of the
%            site by the Earth's rotation during the revolution
%
% Polar and sun-synchronous orbits need a launch close to due North or due
% South. From Cape Canaveral both directions cross inhabited land, so the
% safety sector stops at 32 deg and 111 deg and the inclinations stop at about
% 62 deg; from Vandenberg due South is open sea, so the safety sector contains
% 180 deg and the site reaches polar and retrograde orbits, but not the
% low inclinations of a due-East launch. Each track drifts West by the
% Earth's rotation during one revolution, about 22 deg at 200 km.
%
% The map is cut at 180 deg of longitude; a wedge that crosses it (e.g.
% Kwajalein's) is cut there too.
%
% The safety sector azimuths are used as inertial azimuths, as in Vallado's
% table and lsg.inclinationRange; the Earth-fixed heading differs by a
% few degrees (lsg.rotationGain).
%
% SOURCE
%   Vallado (2013), Table 6-2, p. 341 and Fig. 6-9 (safety sectors); Battin
%   (1999), Fig. 11.5, p. 537 (injection loci from Cape Canaveral);
%   Curtis (2005), Example 6.10, p. 296.
%
% EXAMPLE
%   figure, lsg.plotRangeSafety(lsg.loadSites());

arguments
    sys
    names (1,:) string = defaultSites(sys, ["Cape Canaveral" "Vandenberg"])
    opts.Altitude (1,1) double {mustBePositive} = 200
    opts.Axes (1,1) matlab.graphics.axis.Axes = gca
end

sys = lsg.loadSites(sys);
s   = sys.sites(names, :);
e   = sys.earth;
n   = sqrt(e.mu / (e.radius + opts.Altitude)^3);          % mean motion
t   = linspace(0, 2*pi/n, 721);                           % one revolution
deg = @rad2deg;

ax = opts.Axes;
st = style();
styleAxes(ax);
box(ax, "on");                                            % a map keeps its frame
[clon, clat] = coastlines();
clon = mod(clon + pi, 2*pi) - pi;
clon(abs([diff(clon), 0]) > pi) = NaN;                    % no line across the map
plot(ax, deg(clon), deg(clat), Color=st.gray, LineWidth=0.5, HandleVisibility="off");

colors = siteColors(numel(names));
dashes = ["-" "--"];
h = gobjects(0, 3);                                       % legend: one row per site
for k = 1:numel(names)
    [lat, lon] = deal(s.lat(k), s.lon(k));
    if ~isnan(s.azMin(k))
        % Wedge: rays of 15 deg of arc over the safety sector, clockwise from azMin.
        width = sectorWidth(s.azMin(k), s.azMax(k));
        az = s.azMin(k) + linspace(0, width, 61);
        d  = deg2rad(15);
        latW = asin(sin(lat) * cos(d) + cos(lat) * sin(d) * cos(az));
        lonW = lon + atan2(sin(az) * sin(d) * cos(lat), cos(d) - sin(lat) * sin(latW));
        h(end+1, 1) = patch(ax, deg([lon lonW lon]), deg([lat latW lat]), colors(k, :), FaceAlpha=0.35, ...
            EdgeColor=colors(k, :), DisplayName=sprintf("%s: safety sector $%.0f^\\circ$--$%.0f^\\circ$", ...
            texName(names(k)), deg(s.azMin(k)), deg(s.azMax(k)))); %#ok<AGROW>

        for j = 1:2
            azEnd = s{k, "azMin"} * (j == 1) + s{k, "azMax"} * (j == 2);
            [la, lo] = lsg.groundTrack(lat, lon, azEnd, t, n, e.omega);
            lo(abs([diff(lo), 0]) > pi) = NaN;
            h(end, j+1) = plot(ax, deg(lo), deg(la), dashes(j), Color=colors(k, :), LineWidth=1.25, ...
                Tag="track", DisplayName=sprintf("$\\mathrm{Az} = %.0f^\\circ$: $i = %.1f^\\circ$", ...
                deg(azEnd), deg(lsg.inclination(lat, azEnd))));
            for q = [100 460]                             % arrowheads on the track
                d = [lo(q+1) - lo(q-1); la(q+1) - la(q-1)];
                d = 4 * d / norm(d);                      % [deg]
                p = deg([lo(q); la(q)]) + [d, -d/2 + [-d(2); d(1)]/2, -d/2 - [-d(2); d(1)]/2];
                patch(ax, p(1, :), p(2, :), colors(k, :), EdgeColor="none", Tag="arrowhead", ...
                    HandleVisibility="off");
            end
        end
        plot(ax, deg(lo(end)), deg(la(end)), "o", MarkerSize=5, MarkerFaceColor="w", ...
            MarkerEdgeColor=colors(k, :), LineWidth=1.25, Tag="end", HandleVisibility="off");
    end
    plot(ax, deg(lon), deg(lat), "o", MarkerSize=6, MarkerFaceColor=colors(k, :), ...
        MarkerEdgeColor=st.ink, HandleVisibility="off");
end

daspect(ax, [1 1 1]);
xlim(ax, [-180 180]);  ylim(ax, [-90 90]);
xticks(ax, -180:60:180);  yticks(ax, -90:30:90);
xlabel(ax, "longitude [deg]", st.text{:}, Color=st.ink);
ylabel(ax, "latitude [deg]", st.text{:}, Color=st.ink);
% The legend fills column by column: reshape so that each row is a site.
if isempty(h), return, end                                % no site with a safety sector
lg = legend(ax, reshape(h, 1, []), st.small{:}, Location="southoutside", NumColumns=3, Box="off", ...
    TextColor=st.ink);
lg.ItemTokenSize(1) = 18;                                 % fits the default figure width
end
