function ax = plotLaunchWindows(sys, site, inc, raan, day, opts)
%PLOTLAUNCHWINDOWS Launch windows of one day, and how they merge with latitude.
%
%   ax = lsg.plotLaunchWindows(sys, site, inc, raan, day)
%   ax = lsg.plotLaunchWindows(..., Sites=names, Parent=...)
%
% INPUT
%   sys     anything lsg.loadSites accepts, or its output
%   site    launch site of panel (a)
%   inc     inclination of the target orbit, 0 < inc < pi            [rad]
%   raan    right ascension of its ascending node                   [rad]
%   day     datetime: any time on the day of interest (UTC); a datetime
%           with a time zone is converted to UTC, and the day is its
%           UTC day
%   Sites   sites marked in panel (b), besides site (default: Kourou,
%           Cape Canaveral, Vandenberg, Baikonur, Plesetsk;
%           those of them in sys, or all its sites if none); those that
%           never lie under the orbit are left out
%   Parent  figure or panel to draw in (default: current figure)
%
% OUTPUT
%   ax      the two axes, [a b]
%
% WHAT IS DRAWN
%   (a) right ascension of the site against the time of day: it grows
%       with the Earth's rotation, 360 deg per sidereal day. The site lies
%       in the orbit plane when its right ascension equals raan + lamU
%       (horizontal lines, one per pass, lamU from lsg.siteInPlane); the
%       crossings (dots) are the windows of lsg.launchWindows.
%   (b) time from the ascending-pass window to the descending-pass window
%       against the site latitude, for the same inclination: 12 sidereal
%       hours on the equator, closing to 0 (or 24) as |lat| approaches
%       min(inc, pi - inc), where the site touches the highest point of the
%       track and the two windows merge into one (dotted lines).
%
% Windows depend on the longitude only through a shift of the clock;
% their spacing, panel (b), depends only on latitude and inclination.
%
% SOURCE
%   Larson & Wertz (1999), Fig. 6-12 and Eqs. (6-43)-(6-44), p. 154;
%   Vallado (2013), Eqs. (6-16)-(6-17), pp. 339-340.
%
% EXAMPLE
%   figure, lsg.plotLaunchWindows(lsg.loadSites(), "Baikonur", deg2rad(51.6), ...
%       deg2rad(120), datetime(2026, 12, 13));

arguments
    sys
    site (1,1) string
    inc (1,1) double {mustBeInRange(inc, 0, 3.141592653589793)}   % pi (validators take literals)
    raan (1,1) double {mustBeReal}
    day (1,1) datetime
    opts.Sites (1,:) string = defaultSites(sys, ["Kourou" "Cape Canaveral" "Vandenberg" "Baikonur" "Plesetsk"])
    opts.Parent = gcf
end

if ~isempty(day.TimeZone), day.TimeZone = "UTC"; end   % as lsg.launchWindows
sys   = lsg.loadSites(sys);
[lat, lon] = deal(sys.sites{site, "lat"}, sys.sites{site, "lon"});
omega = sys.earth.omega;
w     = lsg.launchWindows(sys, site, inc, raan, day);   % checks the inputs
day0  = dateshift(day, "start", "day");
deg   = @rad2deg;

st = style();
layout = tiledlayout(opts.Parent, 1, 2, TileSpacing="compact");
ax = [nexttile(layout), nexttile(layout)];
for k = 1:2
    styleAxes(ax(k));
    ax(k).TitleHorizontalAlignment = "left";
end

% (a) Right ascension of the site over the day; a break where it wraps.
h = linspace(0, 24, 1441);
ra = deg(mod(lsg.siderealTime(day0 + hours(h)) + lon, 2*pi));
ra([diff(ra) < 0, false]) = NaN;
plot(ax(1), h, ra, "-", Color=st.ink, LineWidth=1, DisplayName="right ascension of " + texName(site));
[azAsc, azDesc] = lsg.launchAzimuth(lat, inc);
reached = ~isnan(azAsc);                            % the site lies under the orbit
passes = ["ascending" "descending"];
colors = [st.accent; st.teal(4, :)];                % not the site colors of panel (b)
for j = 1:2 * reached
    az = azAsc * (j == 1) + azDesc * (j == 2);
    [~, lamU] = lsg.siteInPlane(lat, az);
    t = w.time(w.pass == passes(j) | w.pass == "vertex");
    if any(w.pass == "vertex"), passes(j) = "single"; end      % |lat| = inc: one pass
    words = sprintf("%s pass, $\\mathrm{Az} = %.1f^\\circ$: %s UTC", passes(j), deg(az), ...
        strjoin(string(t, "HH:mm"), ", "));
    yline(ax(1), deg(mod(raan + lamU, 2*pi)), "--", Color=colors(j, :), LineWidth=1.25, ...
        DisplayName=words);
    plot(ax(1), hours(t - day0), deg(mod(raan + lamU, 2*pi)) + 0*hours(t - day0), "o", ...
        MarkerSize=7, MarkerFaceColor=colors(j, :), MarkerEdgeColor=st.ink, HandleVisibility="off");
    if any(w.pass == "vertex"), break, end
end
xlim(ax(1), [0 24]);  xticks(ax(1), 0:3:24);
ylim(ax(1), [0 360]);  yticks(ax(1), 0:60:360);
xlabel(ax(1), "time of day [h, UTC] on " + string(day0, "yyyy-MM-dd"), st.text{:}, Color=st.ink);
ylabel(ax(1), "right ascension [deg]", st.text{:}, Color=st.ink);
none = ["" ": no window, $|\phi| > \min(i, 180^\circ - i)$"];
title(ax(1), sprintf("(a) %s, orbit $i = %.1f^\\circ$, $\\Omega = %.1f^\\circ$%s", texName(site), deg(inc), ...
    deg(raan), none(2 - reached)), st.text{:}, Color=st.ink, FontWeight="normal");
legend(ax(1), st.small{:}, Location="southoutside", Box="off", TextColor=st.ink);

% (b) Spacing of the two windows against latitude.
m   = min(inc, pi - inc);                       % highest latitude of the track
la  = m * linspace(-1, 1, 401) * (1 - 1e-9);
[a1, a2] = lsg.launchAzimuth(la, inc);
[~, l1] = lsg.siteInPlane(la, a1);
[~, l2] = lsg.siteInPlane(la, a2);
gap = @(l1, l2) mod(l2 - l1, 2*pi) / omega / 3600;
plot(ax(2), deg(la), gap(l1, l2), "-", Color=st.ink, LineWidth=1, HandleVisibility="off");
xline(ax(2), deg([-m m]), ":", Color=st.ink, HandleVisibility="off");
names = unique([opts.Sites site], "stable");      % the site of (a) always included
siteC = siteColors(numel(names));                 % same colors as the other figures
reach = abs(sys.sites{names, "lat"});
reach = find(reach <= m & reach < pi/2).';        % at a pole every polar orbit is always overhead
for k = reach
    la = sys.sites{names(k), "lat"};
    [a1, a2] = lsg.launchAzimuth(la, inc);
    [~, l1] = lsg.siteInPlane(la, a1);
    [~, l2] = lsg.siteInPlane(la, a2);
    plot(ax(2), deg(la), gap(l1, l2), "o", MarkerSize=6, MarkerFaceColor=siteC(k, :), ...
        MarkerEdgeColor=st.ink, DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), deg(la)));
end
xlim(ax(2), deg([-m m]) + [-5 5]);
ylim(ax(2), [0 24]);  yticks(ax(2), 0:3:24);
xlabel(ax(2), "launch site latitude $\phi$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax(2), "ascending to descending window [h]", st.text{:}, Color=st.ink);
title(ax(2), sprintf("(b) any site, orbit $i = %.1f^\\circ$", deg(inc)), st.text{:}, Color=st.ink, ...
    FontWeight="normal");
legend(ax(2), st.small{:}, Location="southoutside", NumColumns=3, Box="off", TextColor=st.ink);
end
