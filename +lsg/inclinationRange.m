function r = inclinationRange(sys, names)
%INCLINATIONRANGE Inclinations reachable by a direct launch from each site.
%
%   r = lsg.inclinationRange(sys)            every site
%   r = lsg.inclinationRange(sys, names)     chosen sites, e.g. ["Kourou" "Baikonur"]
%
% INPUT
%   sys     anything lsg.loadSites accepts, or its output
%   names   site names (default: all)
%
% OUTPUT
%   r       table, one row per site, rows named after the site       [rad]
%             lat         latitude
%             incMin      |lat|: launch due East
%             incMax      pi - |lat|: launch due West
%             incMinSafe  smallest inclination with the azimuth inside the
%             incMaxSafe  site's allowed sector, and the largest; NaN when
%                         the site has no listed sector
%
% Since cos(inc) = cos(lat)*sin(az), the inclination falls as sin(az)
% grows. Over an arc of azimuths, sin(az) is largest at one of the two
% ends, unless the arc contains due East (az = pi/2), where it is 1; it is
% smallest at one of the ends, unless the arc contains due West
% (az = 3*pi/2), where it is -1. So only the two ends and those two
% directions need checking.
%
% A sector runs clockwise from azMin to azMax. azMax = azMin + 2*pi (e.g.
% 0 to 360 deg) is the full circle. A sector limits the Earth-fixed
% azimuth, the direction flown over the ground; as in Vallado's table, it is
% applied here to the inertial azimuth, which differs by a few degrees
% (lsg.rotationGain).
%
% SOURCE
%   Vallado (2013), Table 6-2 and its caption ("Don't forget to evaluate
%   the east/west azimuths for min/max inclinations"), p. 341;
%   Wakker (2015), Table 16.1, p. 384.
%
% EXAMPLE
%   r = lsg.inclinationRange(lsg.loadSites(), ["Cape Canaveral" "Sriharikota"]);
%   rad2deg([r.incMinSafe r.incMaxSafe])     % 28.5-62.3 and 16.9-166.3 deg

arguments
    sys
    names (1,:) string = strings(1, 0)
end

sys   = lsg.loadSites(sys);
sites = sys.sites;
if ~isempty(names)
    sites = sites(names, :);
end
[lat, a, b] = deal(sites.lat, sites.azMin, sites.azMax);

sinMax = max(sin(a), sin(b));
sinMax(inSector(pi/2, a, b)) = 1;
sinMin = min(sin(a), sin(b));
sinMin(inSector(3*pi/2, a, b)) = -1;

r = table(lat, abs(lat), pi - abs(lat), ...
    lsg.inclination(lat, asin(sinMax)), lsg.inclination(lat, asin(sinMin)), ...
    VariableNames=["lat" "incMin" "incMax" "incMinSafe" "incMaxSafe"], RowNames=sites.name);
end
