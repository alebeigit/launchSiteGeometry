function theta = siderealTime(t)
%SIDEREALTIME Greenwich mean sidereal time.
%
%   theta = lsg.siderealTime(t)
%
% INPUT
%   t       datetime array. A time zone, if set, is honored; a datetime
%           without one is read as UT1
%
% OUTPUT
%   theta   Greenwich mean sidereal time: angle from the vernal equinox to
%           the Greenwich meridian, in [0, 2*pi)                    [rad]
%
% The right ascension of a site at longitude lon is theta + lon.
%
% UTC is used in place of UT1. They differ by less than 0.9 s, that is
% less than 0.004 deg of the Earth's rotation.
%
% IMPLEMENTATION NOTE
%   T_UT1 = (JD - 2451545.0)/36525 is computed as the number of days since
%   2000 January 1, 12:00, divided by 36525, with base-MATLAB datetime
%   arithmetic (no Julian-date function needed).
%
% SOURCE
%   Vallado (2013), Eq. (3-47) and Algorithm 15, p. 188;
%   Example 3-5: 1992 August 20, 12:14 UT1 -> 152.578787810 deg.
%
% EXAMPLE
%   rad2deg(lsg.siderealTime(datetime(1992, 8, 20, 12, 14, 0)))   % 152.5788

if ~isempty(t.TimeZone)
    t.TimeZone = "UTC";          % convert to UTC ...
    t.TimeZone = "";             % ... and keep the UTC clock time
end
T = days(t - datetime(2000, 1, 1, 12, 0, 0)) / 36525;      % Julian centuries

s = 67310.54841 + (876600*3600 + 8640184.812866) .* T ...
    + 0.093104 .* T.^2 - 6.2e-6 .* T.^3;                  % GMST in seconds
theta = mod(s, 86400) * (2*pi / 86400);
end
