function ax = plotRotationGain(sys, names, opts)
%PLOTROTATIONGAIN Speed gained from the Earth's rotation, and azimuth shift.
%
%   ax = lsg.plotRotationGain(sys)
%   ax = lsg.plotRotationGain(sys, names, Altitude=..., Parent=...)
%
% INPUT
%   sys       anything lsg.loadSites accepts, or its output
%   names     sites to draw (default: Kourou, Cape Canaveral,
%             Vandenberg, Baikonur, Plesetsk;
%             those of them in sys, or all its sites if none)
%   Altitude  altitude of the circular target orbit [km] (default 200);
%             it sets the inertial speed v = sqrt(mu/(R + Altitude))
%   Parent    figure or panel to draw in (default: current figure)
%
% OUTPUT
%   ax        the three axes, [a b c]
%
% WHAT IS DRAWN
%   (a) the first-order gain vEq cos(i), vEq = omega R = 465 m/s, against the
%       inclination; dots: each site's due-East launch (i = |lat|), the
%       largest gain of the site, whether or not its range-safety sector
%       allows it, where the first-order term is exact. At this scale
%       the exact gain lsg.rotationGain cannot be told from it.
%   (b) exact minus first-order gain for each site over its reachable
%       inclinations: zero due East and due West, at most vEq^2/(2v)
%       (about 14 m/s) in magnitude. This is the only effect of latitude:
%       a given orbit gains almost the same from any site that reaches it.
%   (c) Earth-fixed minus inertial azimuth, azRel - az, against the
%       inertial azimuth: the launcher aims this far off the inertial
%       azimuth, northward for northeast launches.
%
% SOURCE
%   Vallado (2013), Eqs. (6-14)-(6-15), p. 339; Larson & Wertz
%   (1999), Eq. (6-42c), p. 154.
%
% EXAMPLE
%   figure, lsg.plotRotationGain(lsg.loadSites());

arguments
    sys
    names (1,:) string = defaultSites(sys, ["Kourou" "Cape Canaveral" "Vandenberg" "Baikonur" "Plesetsk"])
    opts.Altitude (1,1) double {mustBePositive} = 200
    opts.Parent = gcf
end

sys   = lsg.loadSites(sys);
lat   = sys.sites{names, "lat"};
e     = sys.earth;
v     = sqrt(e.mu / (e.radius + opts.Altitude));          % km/s
vEq   = e.omega * e.radius;
deg   = @rad2deg;
st    = style();

layout = tiledlayout(opts.Parent, 1, 3, TileSpacing="compact");
ax = [nexttile(layout), nexttile(layout), nexttile(layout)];
for k = 1:3
    styleAxes(ax(k));
    ax(k).TitleHorizontalAlignment = "left";
    title(ax(k), "(" + char('a' + k - 1) + ")", st.text{:}, Color=st.ink, FontWeight="normal");
    yline(ax(k), 0, ":", Color=st.ink, HandleVisibility="off");
end

inc = linspace(0, pi, 361);
az  = linspace(0, 2*pi, 721);
plot(ax(1), deg(inc), 1000 * vEq * cos(inc), "-", Color=st.ink, LineWidth=1, ...
    DisplayName="$v_\mathrm{eq} \cos i$");
colors = siteColors(numel(names));
for k = 1:numel(names)
    plot(ax(1), deg(abs(lat(k))), 1000 * vEq * cos(lat(k)), "o", MarkerSize=6, ...
        MarkerFaceColor=colors(k, :), MarkerEdgeColor=st.ink, ...
        DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), deg(lat(k))));
    i = linspace(abs(lat(k)), pi - abs(lat(k)), 241);       % reachable inclinations
    if abs(lat(k)) < pi/2                      % a pole does not move, and has no azimuths
        gain = lsg.rotationGain(lat(k), lsg.launchAzimuth(lat(k), i), v, vEq);
        plot(ax(2), deg(i), 1000 * (gain - vEq * cos(i)), Color=colors(k, :), LineWidth=1.25);
    end
    [~, azRel] = lsg.rotationGain(lat(k), az, v, vEq);
    plot(ax(3), deg(az), deg(mod(azRel - az + pi, 2*pi) - pi), Color=colors(k, :), LineWidth=1.25);
end
xline(ax(3), [90 270], ":", Color=st.ink);

for k = 1:2
    xlim(ax(k), [0 180]);  xticks(ax(k), 0:30:180);
    xlabel(ax(k), "inclination $i$ [deg]", st.text{:}, Color=st.ink);
end
ylabel(ax(1), "speed gained from the Earth's rotation [m/s]", st.text{:}, Color=st.ink);
ylabel(ax(2), "exact minus first-order gain [m/s]", st.text{:}, Color=st.ink);
ylim(ax(2), "padded");
t = yticks(ax(2));  ax(2).YLim(2) = 2*t(end) - t(end-1);   % end on a tick, as (a) and (c)
xlim(ax(3), [0 360]);  xticks(ax(3), 0:45:360);
xlabel(ax(3), "inertial launch azimuth $\mathrm{Az}$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax(3), "Earth-fixed minus inertial azimuth [deg]", st.text{:}, Color=st.ink);

lg = legend(ax(1), st.small{:}, Orientation="horizontal", NumColumns=7, Box="off", TextColor=st.ink);
lg.Layout.Tile = "north";
end
