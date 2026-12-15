function w = launchWindows(sys, site, inc, raan, day)
%LAUNCHWINDOWS Times of one day when a site lies in a target orbit plane.
%
%   w = lsg.launchWindows(sys, site, inc, raan, day)
%
% INPUT
%   sys    anything lsg.loadSites accepts, or its output
%   site   name of the launch site
%   inc    inclination of the target orbit, 0 < inc < pi            [rad]
%   raan   right ascension of its ascending node                   [rad]
%   day    datetime: any time on the day of interest (UTC); a datetime
%          with a time zone is converted to UTC, and the day is its
%          UTC day
%
% OUTPUT
%   w      table, one row per window, in time order:
%            time      launch time (UTC)
%            pass      "ascending", "descending", or "vertex" when the
%                      site is at the highest point of the track
%                      (|lat| = inc or pi - inc: one window per pass)
%            azimuth   inertial launch azimuth for that pass        [rad]
%            safe      true when the azimuth lies in the site's
%                      range-safety sector; false when it does not or
%                      the site has no listed safety sector
%          Empty when the site never lies under the orbit
%          (|lat| > inc or |lat| > pi - inc).
%
% METHOD
%   For each pass, lsg.launchAzimuth gives the azimuth and lsg.siteInPlane
%   the angle lamU from the node to the site, measured along the equator.
%   The site must be at right ascension raan + lamU, so the Greenwich
%   sidereal time is raan + lamU - lon. The site comes back to the plane
%   every sidereal day (86164 s), so a calendar day has one or, rarely,
%   two windows per pass.
%
% As in the sources, the launch is treated as an injection into orbit
% above the site at the window time; an actual launch leaves earlier by
% about the ascent time, during which the Earth keeps turning.
%
% Equatorial orbits (inc = 0 or pi) have no node: from an equatorial site
% every time of day is a window, from any other site none is. The
% function raises an error for them.
%
% SOURCE
%   Vallado (2013), Eqs. (6-16)-(6-17), pp. 339-340; Larson & Wertz (1999),
%   Eqs. (6-43)-(6-44), p. 154 (the angles lamU are found as in
%   lsg.siteInPlane, without quadrant rules).
%
% EXAMPLE
%   sys = lsg.loadSites();
%   w = lsg.launchWindows(sys, "Baikonur", deg2rad(51.6), deg2rad(120), datetime(2026, 12, 13))

arguments
    sys
    site (1,1) string
    inc (1,1) double {mustBeInRange(inc, 0, 3.141592653589793)}   % pi (validators take literals)
    raan (1,1) double {mustBeReal}
    day (1,1) datetime
end

if ~isempty(day.TimeZone), day.TimeZone = "UTC"; end   % same instant, in UTC
sys = lsg.loadSites(sys);
[lat, lon] = deal(sys.sites{site, "lat"}, sys.sites{site, "lon"});
omega = sys.earth.omega;
assert(sin(inc) > 1e-9, "lsg:launchWindows:equatorial", ...
    "An equatorial orbit has no node: from an equatorial site every time is a window, from any other none.");

[azAsc, azDesc, safeAsc, safeDesc] = lsg.launchAzimuth(lat, inc, ...
    sys.sites{site, "azMin"}, sys.sites{site, "azMax"});
azimuth = [azAsc; azDesc];
safe    = [safeAsc; safeDesc];
pass    = ["ascending"; "descending"];
if abs(azAsc - azDesc) < 1e-6                  % site at the vertex of the track
    [azimuth, safe, pass] = deal(azAsc, safeAsc, "vertex");
end

% Seconds after midnight when the Greenwich sidereal time is right.
day0 = dateshift(day, "start", "day");
[~, lamU] = lsg.siteInPlane(lat, azimuth);
first = mod(raan + lamU - lon - lsg.siderealTime(day0), 2*pi) / omega;
s     = [first; first + 2*pi/omega];           % next return to the plane
keep  = s < 86400;                             % false for NaN: no azimuth

pass2 = [pass; pass];
az2   = [azimuth; azimuth];
safe2 = [safe; safe];
w = table(day0 + seconds(s(keep)), pass2(keep), az2(keep), safe2(keep), ...
    VariableNames=["time" "pass" "azimuth" "safe"]);
w = sortrows(w, "time");
end
