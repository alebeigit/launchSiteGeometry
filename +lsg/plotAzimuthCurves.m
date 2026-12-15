function ax = plotAzimuthCurves(sys, names, opts)
%PLOTAZIMUTHCURVES Inclination against launch azimuth, one curve per site.
%
%   ax = lsg.plotAzimuthCurves(sys)
%   ax = lsg.plotAzimuthCurves(sys, names, Axes=ax)
%
% INPUT
%   sys    anything lsg.loadSites accepts, or its output
%   names  sites to draw (default: Kourou, Cape Canaveral,
%          Vandenberg, Baikonur, Plesetsk;
%          those of them in sys, or all its sites if none)
%   Axes   axes to draw in (default: current axes)
%
% WHAT IS DRAWN
%   curves         i(Az) = acos(cos(lat) sin(Az)) for each site; thick
%                  where the azimuth is inside the site's range-safety
%                  sector
%   dashed curve   the equator (lat = 0), where i = |90 deg - Az| for
%                  prograde azimuths
%   dotted lines   due East (Az = 90 deg, i <= 90 deg), due West (Az = 270
%                  deg, i >= 90 deg), polar orbits (i = 90 deg)
%
% Every curve is symmetric about due East and due West, i(180 deg - Az) =
% i(Az): the two passes give the same inclination. Reversing the
% direction of launch gives i(Az + 180 deg) = 180 deg - i(Az). All curves
% pass through i = 90 deg at Az = 0 and 180 deg: due North or South gives
% a polar orbit from any latitude.
%
% SOURCE
%   Vallado (2013), Eq. (6-11), p. 338; safety sectors from Table 6-2, p. 341.
%
% EXAMPLE
%   figure, lsg.plotAzimuthCurves(lsg.loadSites());

arguments
    sys
    names (1,:) string = defaultSites(sys, ["Kourou" "Cape Canaveral" "Vandenberg" "Baikonur" "Plesetsk"])
    opts.Axes (1,1) matlab.graphics.axis.Axes = gca
end

sys   = lsg.loadSites(sys);
sites = sys.sites(names, :);
ax    = opts.Axes;
st    = style();
styleAxes(ax);

az  = linspace(0, 2*pi, 721);
deg = @rad2deg;
plot(ax, deg(az), deg(lsg.inclination(0, az)), "--", Color=st.ink, LineWidth=0.75, DisplayName="equator");
colors = siteColors(height(sites));
for k = 1:height(sites)
    inc = deg(lsg.inclination(sites.lat(k), az));
    plot(ax, deg(az), inc, Color=colors(k, :), LineWidth=1, ...
        DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), deg(sites.lat(k))));
    safe = sectorAzimuths(sites.azMin(k), sites.azMax(k));
    plot(ax, deg(safe), deg(lsg.inclination(sites.lat(k), safe)), Color=colors(k, :), LineWidth=3, HandleVisibility="off");
end
plot(ax, NaN, NaN, Color=st.gray, LineWidth=3, DisplayName="range-safety sector");
% Due East and due West, over the inclinations the curves take there.
plot(ax, [90 90 NaN 270 270], [0 90 NaN 90 180], ":", Color=st.ink, HandleVisibility="off");
yline(ax, 90, ":", Color=st.ink, HandleVisibility="off");

xlim(ax, [0 360]);  ylim(ax, [0 180]);
xticks(ax, 0:45:360);  yticks(ax, 0:30:180);
xlabel(ax, "inertial launch azimuth $\mathrm{Az}$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax, "inclination $i$ [deg]", st.text{:}, Color=st.ink);
% Below the axes: inside, the legend would cover curves.
legend(ax, st.small{:}, Location="southoutside", NumColumns=3, Box="off", TextColor=st.ink);
end
