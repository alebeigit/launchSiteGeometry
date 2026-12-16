function ax = plotLaunchWindows(sys, site, inc, raan, day, opts)
%PLOTLAUNCHWINDOWS Why a site has two launch windows a day, and how far apart they are.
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
%   (a) the sphere seen from the stars: latitude against right ascension,
%       counted from the ascending node of the orbit. Curve: the trace of
%       the orbit plane, which stays still; coral where the satellite
%       heads North, blue where it heads South. Horizontal line: the path
%       of the site, carried East by the Earth's rotation, with its place
%       every 3 h (UTC). The site is in the orbit plane where the two meet
%       (large dots), at the angles lamU of lsg.siteInPlane: the windows
%       of lsg.launchWindows.
%   (b) time between the two windows against the site latitude, for the
%       same inclination: from the ascending to the descending one (solid)
%       and from the descending to the next ascending one (dashed), one
%       sidereal day together. The dots mark the shorter of the two. Both
%       are half a sidereal day on the equator; the shorter closes to 0 as
%       |lat| approaches min(inc, pi - inc) (dotted lines), where the
%       site's path only touches the trace.
%
% North of the equator the ascending window opens the shorter interval for
% a prograde orbit, the descending one for a retrograde orbit; South of it
% the other way round.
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

% (a) The trace and the path of the site, right ascension from the node.
m    = min(inc, pi - inc);                      % highest latitude of the trace
fromNode = @(ra) mod(ra - raan, 2*pi);
colors = [st.accent; st.teal(4, :)];            % not the site colors of panel (b)
words  = ["trace, satellite northbound" "trace, satellite southbound"];
for j = 1:2
    u    = linspace(-pi/2, pi/2, 181) + (j - 1) * pi;
    lam  = unwrap(atan2(cos(inc) * sin(u), cos(u)));
    lam  = lam + (j - 1) * pi - lam(91);        % centered on the node of this half
    trace = deg(asin(sin(inc) * sin(u)));
    trace(abs(trace) > 90 - 1e-4) = NaN;        % a polar orbit: no right ascension at the pole
    for turn = deg([0 2*pi])
        x = deg(lam) + turn;
        x(x < -1e-9 | x > 360 + 1e-9) = NaN;
        if all(isnan(x)), continue, end
        h = plot(ax(1), x, trace, "-", Color=colors(j, :), LineWidth=1.75, DisplayName=words(j));
        if turn > 0, h.HandleVisibility = "off"; end
    end
end
plot(ax(1), [0 360], deg([lat lat]), "-", Color=st.ink, LineWidth=1, DisplayName="path of " + texName(site));

[azAsc, azDesc] = lsg.launchAzimuth(lat, inc);
reached = ~isnan(azAsc);                        % the site lies under the orbit
passes  = ["ascending" "descending"];
xWindow = zeros(1, 0);
for j = 1:2 * reached
    az = azAsc * (j == 1) + azDesc * (j == 2);
    [~, lamU] = lsg.siteInPlane(lat, az);
    t = w.time(w.pass == passes(j) | w.pass == "vertex");
    if any(w.pass == "vertex"), passes(j) = "single"; end      % |lat| = inc: one window
    xWindow(end+1) = deg(mod(lamU, 2*pi)); %#ok<AGROW>
    plot(ax(1), xWindow(end), deg(lat), "o", MarkerSize=7, MarkerFaceColor=colors(j, :), ...
        MarkerEdgeColor=st.ink, DisplayName=sprintf( ...
        "%s window: $\\lambda_u = %.1f^\\circ$, $\\mathrm{Az} = %.1f^\\circ$, %s UTC", ...
        passes(j), xWindow(end), deg(az), strjoin(string(t, "HH:mm"), ", ")));
    if passes(j) == "single", break, end
end

% The site every 3 h; its hour on the side of the equator, away from the
% trace's far point, and left out next to a window or an end of the axis.
top = min(90, 15 * ceil((deg(max(m, abs(lat))) + 5) / 15));
h  = 0:3:21;
xh = deg(fromNode(lsg.siderealTime(day0) + lon + omega * 3600 * h));
plot(ax(1), xh, deg(lat) + 0*xh, "|", Color=st.ink, MarkerSize=6, LineWidth=1, HandleVisibility="off");
side = ["bottom" "top"];
for k = find(all(abs(xh.' - [xWindow 0 360]) > 12, 2)).'
    text(ax(1), xh(k), deg(lat) - top / 20 * sign(lat + eps), h(k) + " h", st.small{:}, Color=st.ink, ...
        HorizontalAlignment="center", VerticalAlignment=side(1 + (lat >= 0)), Clipping="on");
end
xlim(ax(1), [0 360]);  xticks(ax(1), 0:45:360);
ylim(ax(1), [-top top]);  yticks(ax(1), -90:15:90);
xlabel(ax(1), "right ascension from the ascending node, $\alpha - \Omega$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax(1), "latitude [deg]", st.text{:}, Color=st.ink);
none = ["" ": no window, $|\phi| > \min(i, 180^\circ - i)$"];
title(ax(1), sprintf("(a) %s on %s, orbit $i = %.1f^\\circ$, $\\Omega = %.1f^\\circ$%s", texName(site), ...
    string(day0, "yyyy-MM-dd"), deg(inc), deg(raan), none(2 - reached)), st.text{:}, Color=st.ink, ...
    FontWeight="normal");
legend(ax(1), st.small{:}, Location="southoutside", Box="off", TextColor=st.ink);

% (b) Time between the two windows against latitude.
la  = m * linspace(-1, 1, 401) * (1 - 1e-9);
[ascDesc, descAsc] = spacing(la, inc, omega);
plot(ax(2), deg(la), ascDesc, "-", Color=st.ink, LineWidth=1, DisplayName="ascending to descending");
plot(ax(2), deg(la), descAsc, "--", Color=st.ink, LineWidth=1, DisplayName="descending to ascending");
xline(ax(2), deg([-m m]), ":", Color=st.ink, HandleVisibility="off");
names = unique([opts.Sites site], "stable");      % the site of (a) always included
siteC = siteColors(numel(names));                 % same colors as the other figures
reach = abs(sys.sites{names, "lat"});
reach = find(reach <= m & reach < pi/2).';        % at a pole every polar orbit is always overhead
for k = reach
    la = sys.sites{names(k), "lat"};
    [ascDesc, descAsc] = spacing(la, inc, omega);
    plot(ax(2), deg(la), min(ascDesc, descAsc), "o", MarkerSize=6, MarkerFaceColor=siteC(k, :), ...
        MarkerEdgeColor=st.ink, DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), deg(la)));
end
xlim(ax(2), deg([-m m]) + [-5 5]);
ylim(ax(2), [0 24]);  yticks(ax(2), 0:3:24);
xlabel(ax(2), "launch site latitude $\phi$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax(2), "time between the windows [h]", st.text{:}, Color=st.ink);
title(ax(2), sprintf("(b) any site, orbit $i = %.1f^\\circ$", deg(inc)), st.text{:}, Color=st.ink, ...
    FontWeight="normal");
legend(ax(2), st.small{:}, Location="southoutside", NumColumns=2, Box="off", TextColor=st.ink);
end

function [ascDesc, descAsc] = spacing(lat, inc, omega)
% Hours from the ascending to the descending window, and from that to the
% next ascending one.
[azAsc, azDesc] = lsg.launchAzimuth(lat, inc);
[~, lamAsc]  = lsg.siteInPlane(lat, azAsc);
[~, lamDesc] = lsg.siteInPlane(lat, azDesc);
ascDesc = mod(lamDesc - lamAsc, 2*pi) / omega / 3600;
descAsc = 2*pi / omega / 3600 - ascDesc;
end
