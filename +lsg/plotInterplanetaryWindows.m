function ax = plotInterplanetaryWindows(sys, site, ra, dec, day, opts)
%PLOTINTERPLANETARYWINDOWS The launch windows of one day toward a departure asymptote.
%
%   ax = lsg.plotInterplanetaryWindows(sys, site, ra, dec, day)
%   ax = lsg.plotInterplanetaryWindows(..., Azimuths=[azMin azMax], Parent=...)
%
% INPUT
%   sys, site, ra, dec, day, Azimuths   as for lsg.interplanetaryWindows
%   Parent   figure or panel to draw in (default: current figure)
%
% OUTPUT
%   ax       the two axes, [a b]
%
% WHAT IS DRAWN
%   (a) the sphere seen from the stars: latitude (declination) against
%       right ascension, counted from the asymptote, which stays still
%       (star). Horizontal line: the path of the site, carried East by the
%       Earth's rotation, with its place every 3 h (UTC), thick while a
%       window is open. Curves: the traces from the site to the asymptote
%       when a window opens (solid) and closes (dashed), the short way in
%       coral, the long way in blue. Dots: the site at those times.
%   (b) the launch azimuth that reaches the asymptote against the time of
%       day, the short way and the long way; shaded, the allowed azimuths;
%       the curves are thick inside them, while a window is open. The
%       azimuths run from 0 to 180 deg if that holds the allowed ones,
%       otherwise from 0 to 360 deg.
%
% The windows are those of lsg.interplanetaryWindows: they open on the given
% day, and one may close on the next.
%
% SOURCE
%   Panel (a): Sergeyevsky, Snyder & Cunniff (1983), Fig. 14, p. 12;
%   panel (b): Clarke (1963), Fig. 7, p. 1562; Wakker (2015), Fig. 18.3, p. 443.
%
% EXAMPLE
%   figure, lsg.plotInterplanetaryWindows(lsg.loadSites(), "Cape Canaveral", ...
%       deg2rad(13.741), deg2rad(5.968), datetime(2027, 6, 20));

arguments
    sys
    site (1,1) string
    ra (1,1) double {mustBeFinite}
    dec (1,1) double {mustBeInRange(dec, -1.5707963, 1.5707963)}   % pi/2 (validators take literals)
    day (1,1) datetime
    opts.Azimuths (1,2) double = [NaN NaN]
    opts.Parent = gcf
end

if ~isempty(day.TimeZone), day.TimeZone = "UTC"; end   % as lsg.interplanetaryWindows
sys = lsg.loadSites(sys);
w   = lsg.interplanetaryWindows(sys, site, ra, dec, day, Azimuths=opts.Azimuths);   % checks the inputs
limits = opts.Azimuths;
if any(isnan(limits)), limits = sys.sites{site, ["azMin" "azMax"]}; end
[lat, lon] = deal(sys.sites{site, "lat"}, sys.sites{site, "lon"});
omega = sys.earth.omega;
day0  = dateshift(day, "start", "day");
x0    = lon + lsg.siderealTime(day0) - ra;      % right ascension from the asymptote at 0 h
fromAsymptote = @(t) x0 + omega * seconds(t - day0);
deg   = @rad2deg;

st = style();
layout = tiledlayout(opts.Parent, 1, 2, TileSpacing="compact");
ax = [nexttile(layout), nexttile(layout)];
for k = 1:2
    styleAxes(ax(k));
    ax(k).TitleHorizontalAlignment = "left";
end
ways   = ["short" "long"];
colors = [st.accent; st.teal(4, :)];
lines  = ["-" "--"];
events = ["opens" "closes"];

% (a) The site, the asymptote and the traces between them. First the path
% of the site, then each window.
plot(ax(1), [-360 0], deg([lat lat]), "-", Color=st.ink, LineWidth=1, DisplayName="path of " + texName(site));
top = max(abs([lat dec]));
[~, once] = unique(w.way, "stable");            % a window that opens twice in the day: draw it once
for j = once.'
    c = colors(ways == w.way(j), :);
    x = linspace(fromAsymptote(w.open(j)), fromAsymptote(w.close(j)), 181);
    plot(ax(1), wrapped(x), deg(lat) + 0*x, "-", Color=c, LineWidth=4, HandleVisibility="off");
    t   = [w.open(j) w.close(j)];
    az  = [w.azOpen(j) w.azClose(j)];
    arc = [w.arcOpen(j) w.arcClose(j)];
    for e = 1:2
        inc = lsg.inclination(lat, az(e));
        [u0, raSite] = lsg.siteInPlane(lat, az(e));
        u  = u0 + linspace(0, 1, 721) * arc(e) * (1 - 1e-6);
        la = asin(sin(inc) * sin(u));
        x  = fromAsymptote(t(e)) + unwrap(atan2(cos(inc) * sin(u), cos(u))) - raSite;
        top = max(top, max(abs(la)));
        plot(ax(1), wrapped(x), deg(la), lines(e), Color=c, LineWidth=1.5, DisplayName=sprintf( ...
            "%s way %s %s: $\\mathrm{Az} = %.0f^\\circ$, $\\psi = %.0f^\\circ$", ...
            w.way(j), events(e), string(t(e), "HH:mm"), deg(az(e)), deg(arc(e))));
        plot(ax(1), wrapped(fromAsymptote(t(e))), deg(lat), "o", MarkerSize=6, MarkerFaceColor=c, ...
            MarkerEdgeColor=st.ink, HandleVisibility="off");
    end
end
plot(ax(1), [-360 0], deg([dec dec]), "p", MarkerSize=12, MarkerFaceColor=st.ink, MarkerEdgeColor="w", ...
    Clipping="off", DisplayName=sprintf("asymptote, $\\delta_\\infty = %.1f^\\circ$", deg(dec)));

% The site every 3 h, below or else above its path, where no curve or dot is near.
top = min(90, 15 * ceil((deg(top) + 5) / 15));
xh  = mod(deg(x0 + omega * 3600 * (0:3:21)), 360) - 360;
plot(ax(1), xh, deg(lat) + 0*xh, "|", Color=st.ink, MarkerSize=6, LineWidth=1, HandleVisibility="off");
xlim(ax(1), [-360 0]);  xticks(ax(1), -360:45:0);
ylim(ax(1), [-top top]);  yticks(ax(1), -90:15:90);
xlabel(ax(1), "right ascension from the asymptote, $\alpha - \alpha_\infty$ [deg]", st.text{:}, Color=st.ink);
ylabel(ax(1), "latitude, declination [deg]", st.text{:}, Color=st.ink);
none = ["" ": no window"];
title(ax(1), sprintf("(a) %s on %s%s", texName(site), string(day0, "yyyy-MM-dd"), none(1 + isempty(once))), ...
    st.text{:}, Color=st.ink, FontWeight="normal");
curves = findall(ax(1), "Type", "line");
P = [cell2mat(get(curves, "XData").'); cell2mat(get(curves, "YData").')].';
for k = 1:numel(xh)
    if xh(k) < -351 || xh(k) > -9, continue, end
    for side = [-1 1]
        y = deg(lat) + side * top * [1/20, 1/20 + 1/9];                               % room of the label
        if any(abs(P(:, 1) - xh(k)) < 9 & P(:, 2) > min(y) & P(:, 2) < max(y)), continue, end
        text(ax(1), xh(k), mean(y), 3*(k - 1) + " h", st.small{:}, Color=st.ink, ...
            HorizontalAlignment="center", VerticalAlignment="middle", Clipping="on");
        break
    end
end
legend(ax(1), st.small{:}, Location="southoutside", Box="off", TextColor=st.ink);

% (b) Launch azimuth against the time of day.
t  = linspace(0, 86400, 2881);
az = lsg.asymptoteAzimuth(lat, dec, x0 + omega * t);
az = [az; mod(az + pi, 2*pi)];
allowed = sectorAzimuths(limits(1), limits(2));
yTop = 360;
if max(allowed) <= pi + 1e-9 && ~any(isnan(allowed)), yTop = 180; end
for piece = [allowed(1:361).' allowed(end-360:end).']     % the same piece twice, or the two pieces
    y = deg(piece([1 end]));
    patch(ax(2), [0 24 24 0], y([1 1 2 2]), st.teal(1, :), FaceAlpha=0.35 / (1 + (numel(allowed) == 361)), ...
        EdgeColor="none", HandleVisibility="off");
end
patch(ax(2), NaN, NaN, st.teal(1, :), FaceAlpha=0.35, EdgeColor="none", DisplayName=sprintf( ...
    "allowed azimuths, $%.0f^\\circ$ to $%.0f^\\circ$", deg(limits(1)), deg(limits(2))));
for k = 1:2
    y = deg(az(k, :));
    y(y > yTop | [false, abs(diff(y)) > 90]) = NaN;        % the jump through North, or of the steepest curve
    plot(ax(2), t/3600, y, "-", Color=colors(k, :), LineWidth=1, DisplayName="the " + ways(k) + " way");
    y(~inSector(az(k, :), limits(1), limits(2))) = NaN;
    plot(ax(2), t/3600, y, "-", Color=colors(k, :), LineWidth=3, HandleVisibility="off");
end
hour = @(t) mod(seconds(t - day0) * omega, 2*pi) / omega / 3600;       % the same event on this day
for j = once.'
    c = colors(ways == w.way(j), :);
    plot(ax(2), [hour(w.open(j)) hour(w.close(j))], deg([w.azOpen(j) w.azClose(j)]), "o", MarkerSize=6, ...
        MarkerFaceColor=c, MarkerEdgeColor=st.ink, LineStyle="none", HandleVisibility="off");
end
xlim(ax(2), [0 24]);  xticks(ax(2), 0:3:24);
ylim(ax(2), [0 yTop]);  yticks(ax(2), 0:yTop/12:yTop);
xlabel(ax(2), "time of day, UTC [h]", st.text{:}, Color=st.ink);
ylabel(ax(2), "launch azimuth $\mathrm{Az}$ [deg]", st.text{:}, Color=st.ink);
title(ax(2), "(b) azimuth that reaches the asymptote", st.text{:}, Color=st.ink, FontWeight="normal");
legend(ax(2), st.small{:}, Location="southoutside", NumColumns=3, Box="off", TextColor=st.ink);
end

function x = wrapped(x)
% Right ascensions from the asymptote in degrees, in [-360, 0), with a gap
% where a curve leaves one side of the panel and enters the other.
x = mod(rad2deg(x), 360) - 360;
x([false, abs(diff(x)) > 180]) = NaN;
end
