function w = interplanetaryWindows(sys, site, ra, dec, day, opts)
%INTERPLANETARYWINDOWS Launch windows of one day toward a departure asymptote.
%
%   w = lsg.interplanetaryWindows(sys, site, ra, dec, day)
%   w = lsg.interplanetaryWindows(..., Azimuths=[azMin azMax])
%
% INPUT
%   sys       anything lsg.loadSites accepts, or its output
%   site      name of the launch site
%   ra, dec   right ascension and declination of the departure
%             asymptote, the direction of the hyperbolic excess
%             velocity (RLA and DLA); |dec| < pi/2                  [rad]
%   day       datetime: any time on the day of interest (UTC); a datetime
%             with a time zone is converted to UTC, and the day is its
%             UTC day
%   Azimuths  allowed launch azimuths, clockwise from azMin to azMax
%             (default: the range-safety sector of the site). Two equal
%             values give the instants of that one azimuth          [rad]
%
% OUTPUT
%   w         table, one row per window that opens on that day, in time order:
%               way                 "short" (arc below pi) or "long"
%               open, close         launch times (UTC); close may fall
%                                   on the next day
%               azOpen, azClose     inertial launch azimuths          [rad]
%               arcOpen, arcClose   arc flown from the site to the
%                                   asymptote                         [rad]
%             Empty when no allowed azimuth gives a plane that contains
%             the asymptote.
%
% METHOD
%   The orbit plane must contain the site and the asymptote. An azimuth
%   gives the inclination; both the site and the asymptote are then points
%   of known latitude on the orbit, and lsg.siteInPlane locates them from
%   the node. The difference of their right ascensions gives the time, as
%   in lsg.launchWindows. The ends of the azimuth interval give the times
%   when a window may open or close; lsg.asymptoteAzimuth tells, between
%   them, whether the azimuth is allowed. The two ways along the great
%   circle are treated apart: on each the azimuth varies continuously.
%   The site comes back every sidereal day (86164 s), so a window that
%   opens just after 0 h can open again before 24 h. A window that never
%   closes is given from 0 h to 24 h.
%
% FRAME
%   ra and dec must refer to the equinox and the equator of date, as sidereal
%   time and latitude do. Trajectory programs give them in the J2000 (ICRF)
%   frame; to first order, T centuries after 2000,
%       ra  -> ra  + (m + n*sin(ra)*tan(dec))*T,    m = 4612.4 arcsec,
%       dec -> dec + n*cos(ra)*T,                   n = 2004.3 arcsec,
%   from the linear terms of Vallado (2013), Eq. (3-88), p. 228.
%
% As in lsg.launchWindows, the launch is an injection into orbit above the
% site at the window time, and the safety sector is applied to the
% inertial azimuth.
%
% SOURCE
%   Clarke (1963), Eqs. (8)-(22), pp. 1561-1562; Sergeyevsky, Snyder & Cunniff
%   (1983), pp. 9-13; Wakker (2015), Eqs. (18.1)-(18.2), pp. 442-443.
%
% EXAMPLE
%   w = lsg.interplanetaryWindows(lsg.loadSites(), "Cape Canaveral", ...
%       deg2rad(13.741), deg2rad(5.968), datetime(2027, 6, 20))

arguments
    sys
    site (1,1) string
    ra (1,1) double {mustBeFinite}
    dec (1,1) double {mustBeInRange(dec, -1.5707963, 1.5707963)}   % pi/2 (validators take literals)
    day (1,1) datetime {mustBeNonmissing}
    opts.Azimuths (1,2) double = [NaN NaN]
end

if ~isempty(day.TimeZone), day.TimeZone = "UTC"; end   % same instant, in UTC
sys = lsg.loadSites(sys);
[lat, lon] = deal(sys.sites{site, "lat"}, sys.sites{site, "lon"});
omega  = sys.earth.omega;
limits = opts.Azimuths;
if all(isnan(limits)), limits = sys.sites{site, ["azMin" "azMax"]}; end
assert(~all(isnan(limits)), "lsg:interplanetaryWindows:noSector", ...
    "%s has no listed range-safety sector: give the allowed azimuths with Azimuths=[azMin azMax].", site);
assert(all(abs(limits) <= 4*pi), "lsg:interplanetaryWindows:azimuths", ...      % false for NaN
    "The allowed azimuths must be two finite angles in radians.");
assert(abs(lat) < pi/2, "lsg:interplanetaryWindows:pole", ...
    "The launch azimuth is undefined at a pole: %s must lie strictly between the poles.", site);

% x: right ascension of the site minus that of the asymptote. On each way
% the allowed azimuths can begin or end only where the azimuth is one of the
% limits, or where the site passes the meridian of the asymptote: there
% the azimuth jumps if |dec| = |lat|.
[xLimit, arcLimit] = siteFromAsymptote(lat, limits, dec);
day0 = dateshift(day, "start", "day");
x0   = lon + lsg.siderealTime(day0) - ra;       % at 0 h
turn = 2*pi;
w = table(strings(0, 1), NaT(0, 1, TimeZone=day.TimeZone), NaT(0, 1, TimeZone=day.TimeZone), ...
    zeros(0, 1), zeros(0, 1), zeros(0, 1), zeros(0, 1), ...
    VariableNames=["way" "open" "close" "azOpen" "azClose" "arcOpen" "arcClose"]);
ways = ["short" "long"];
for k = 1:2
    on = (arcLimit < pi) == (k == 1) & ~isnan(xLimit);
    x  = sort([mod(xLimit(on), turn); 0; pi]);
    width = diff([x; x(1) + turn]);
    if limits(1) ~= limits(2)                   % two limits at the same x: no interval between
        x = x(width > 1e-7);                    % them (1.4 ms), and the azimuth is arbitrary
        width = diff([x; x(1) + turn]);
    end
    in = inSector(azimuthOf(x + width/2), limits(1), limits(2));
    first = find(in & ~circshift(in, 1));       % a window opens at x(first)
    last  = find(in & ~circshift(in, -1));      % and closes at the end of interval last
    if all(in), [x, width, first, last] = deal(mod(x0, turn), turn, 1, 1); end     % open all day
    for j = 1:numel(first)
        n = last(find(last >= first(j), 1));
        if isempty(n), n = last(1); end
        xOpen = x(first(j));
        span  = mod(x(n) + width(n) - xOpen, turn);
        if all(in), span = 86400 * omega; end
        ends  = xOpen + [0 span] + min(1e-7, span/2) * [1 -1];      % just inside
        [az, arc] = azimuthOf(ends);
        starts = mod(xOpen - x0, turn) / omega;
        if span < turn, starts = starts : turn/omega : 86400 - 1e-3; end
        for s = starts
            w(end+1, :) = {ways(k), day0 + seconds(s), day0 + seconds(s + span/omega), ...
                az(1), az(2), arc(1), arc(2)}; %#ok<AGROW>
        end
    end
end
w = sortrows(w, "open");

    function [az, arc] = azimuthOf(x)
        [az, arc] = lsg.asymptoteAzimuth(lat, dec, x);
        if k == 2, [az, arc] = deal(mod(az + pi, turn), turn - arc); end
    end
end

function [x, arc] = siteFromAsymptote(lat, az, dec)
% Right ascension of the site minus that of the asymptote, and arc from the
% site to the asymptote, for launch azimuths az: two solutions each, NaN
% where the plane never contains the asymptote. The asymptote is treated as
% a second site, at latitude dec, of the same orbit: Wakker (2015), Eq. (18.1).
[azAsc, azDesc] = lsg.launchAzimuth(dec, lsg.inclination(lat, az));
[u0, raSite] = lsg.siteInPlane(lat, az);
[u,  raInf]  = lsg.siteInPlane(dec, [azAsc; azDesc]);
x   = reshape(raSite - raInf, [], 1);
arc = reshape(mod(u - u0, 2*pi), [], 1);
end
