function ax = plotReachMap(sys, names, opts)
%PLOTREACHMAP Which inclinations each site reaches by a direct launch.
%
%   ax = lsg.plotReachMap(sys)
%   ax = lsg.plotReachMap(sys, names, Axes=ax)
%
% Map of |latitude| against inclination. A direct launch from latitude
% lat reaches |lat| <= i <= 180 deg - |lat|: a wedge that closes at the
% poles, where only polar orbits start.
%
% INPUT
%   sys    anything lsg.loadSites accepts, or its output
%   names  sites to draw (default: Kourou, Cape Canaveral,
%          Vandenberg, Baikonur, Plesetsk;
%          those of them in sys, or all its sites if none)
%   Axes   axes to draw in (default: current axes)
%
% WHAT IS DRAWN
%   shading        light green: reachable by a direct launch; gray: not reachable
%   gray lines     constant launch azimuth, labeled at lat = 0 with the
%                  northbound azimuth Az; the southbound azimuth 180 deg - Az
%                  gives the same line
%   site segments  thin: all reachable inclinations (lsg.inclinationRange,
%                  incMin to incMax); thick: those inside the range-safety
%                  sector (incMinSafe to incMaxSafe). Sites are named in
%                  the legend.
%   dotted lines   reference orbits, named on the right:
%                  GEO      geostationary, 0 deg
%                  ISS      International Space Station, 51.6 deg,
%                           Wakker (2015), p. 375
%                  Molniya  63.4 deg, Larson & Wertz (1999), Fig. 6-5, p. 139
%                  SSO      sun-synchronous at 759 km, 98.43 deg,
%                           Curtis (2005), Example 4.7, p. 181
%                  Polar orbits are the azimuth line 0 | 180 deg.
%
% SOURCE
%   Vallado (2013), Eq. (6-11) and Table 6-2, pp. 338-341.
%
% EXAMPLE
%   figure, lsg.plotReachMap(lsg.loadSites());

arguments
    sys
    names (1,:) string = defaultSites(sys, ["Kourou" "Cape Canaveral" "Vandenberg" "Baikonur" "Plesetsk"])
    opts.Axes (1,1) matlab.graphics.axis.Axes = gca
end

sys = lsg.loadSites(sys);
r   = lsg.inclinationRange(sys, names);
ax  = opts.Axes;
st  = style();
styleAxes(ax);
small = {"Interpreter", "latex", "FontSize", 8, "Color", st.ink};

patch(ax, [0 90 0], [0 90 180], 0.35 * st.teal(1, :) + 0.65, EdgeColor=st.ink, ...
    DisplayName="reachable directly");
patch(ax, Faces=[1 2 3; 4 5 6], Vertices=[0 0; 90 90; 90 0; 0 180; 90 90; 90 180], ...
    FaceColor=[0.93 0.93 0.93], EdgeColor="none", DisplayName="not reachable");

% Lines of constant azimuth, labeled with the northbound azimuth Az;
% the southbound one, 180 deg - Az, gives the same line. The lines bend
% toward i = 90 deg, so each label sits on the side its line bends away
% from: below for i <= 90 deg, above for i > 90 deg. There they also
% clear the reference orbits.
lat = linspace(0, pi/2, 91);
for azDeg = [0:15:75, 285:15:345]
    inc = rad2deg(lsg.inclination(lat, deg2rad(azDeg)));
    plot(ax, rad2deg(lat), inc, "-", Color=st.gray, LineWidth=0.5, HandleVisibility="off");
    above = inc(1) > 90;
    align = ["top" "bottom"];
    text(ax, 0.5, inc(1) + 0.8 * (2*above - 1), sprintf("$%g^\\circ$", azDeg), small{:}, ...
        VerticalAlignment=align(above + 1));
end
plot(ax, NaN, NaN, "-", Color=st.gray, LineWidth=0.5, ...
    DisplayName="constant azimuth (northbound)");

% Reference orbits; polar orbits (90 deg) are the line Az = 0 | 180 deg.
refs = ["GEO" "ISS" "Molniya" "SSO"];
iRef = [0 51.6 63.4 98.43];
yline(ax, iRef, ":", Color=st.ink, HandleVisibility="off");
text(ax, 90 + 0*iRef, iRef, " " + refs, small{:}, Clipping="off");

colors = siteColors(numel(names));
x = rad2deg(abs(r.lat));
for k = 1:numel(names)
    plot(ax, [x(k) x(k)], rad2deg([r.incMin(k) r.incMax(k)]), Color=colors(k, :), ...
        LineWidth=0.75, HandleVisibility="off");
    plot(ax, [x(k) x(k)], rad2deg([r.incMinSafe(k) r.incMaxSafe(k)]), Color=colors(k, :), ...
        LineWidth=3, DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), rad2deg(r.lat(k))));
end
plot(ax, NaN, NaN, Color=st.gray, LineWidth=0.75, DisplayName="site: all inclinations");
plot(ax, NaN, NaN, Color=st.gray, LineWidth=3, DisplayName="site: range-safety sector");

xlim(ax, [0 90]);  ylim(ax, [0 180]);
xticks(ax, 0:15:90);  yticks(ax, 0:30:180);
xlabel(ax, "launch site latitude $|\phi|$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax, "inclination $i$ [deg]", st.text{:}, Color=st.ink);
% Below the axes: inside, the legend would cover sites or reference lines.
legend(ax, st.small{:}, Location="southoutside", NumColumns=2, Box="off", TextColor=st.ink);
end
