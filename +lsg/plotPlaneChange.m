function ax = plotPlaneChange(sys, names, opts)
%PLOTPLANECHANGE Cost of making each site's lowest orbit equatorial.
%
%   ax = lsg.plotPlaneChange(sys)
%   ax = lsg.plotPlaneChange(sys, names, Altitude=..., Axes=...)
%
% INPUT
%   sys       anything lsg.loadSites accepts, or its output
%   names     sites to mark (default: Kourou, Cape Canaveral,
%             Vandenberg, Baikonur, Plesetsk;
%             those of them in sys, or all its sites if none)
%   Altitude  altitude of the circular parking orbit and of the perigee
%             of the transfer orbit [km] (default 200)
%   Axes      axes to draw in (default: current axes)
%
% WHAT IS DRAWN
%   The launcher enters the lowest inclination its site allows, iMin: |lat|,
%   due East, if the range-safety sector contains due East or the site has
%   no sector, else incMinSafe of lsg.inclinationRange. Reaching the
%   equator then takes a plane change dInc = iMin, made with an impulse at
%   a node (lsg.planeChangeDv). Three ways:
%   solid    in the circular parking orbit, speed v: 2 v sin(dInc/2)
%   dotted   at the apogee of the geostationary transfer orbit (perigee
%            at Altitude, apogee at the geostationary radius), as a burn
%            of its own: 2 va sin(dInc/2)
%   dashed   at the same apogee, combined with the circularization burn:
%            the extra cost over the coplanar burn vGEO - va,
%            sqrt(va^2 + vGEO^2 - 2 va vGEO cos(dInc)) - (vGEO - va)
%   dots     each site's iMin on the three curves
%
% A plane change costs in proportion to the speed, so it belongs at the
% apogee, where the speed is about a fifth of the parking-orbit speed.
% Combined with a burn that is needed anyway, it adds a velocity at right
% angles to a large one and costs to second order in the angle. At 200 km:
% from Kourou 14 m/s; from Baikonur 0.80 km/s, against 1.25 km/s for a
% burn of its own at the same apogee and 6.1 km/s in the parking orbit.
%
% SOURCE
%   Curtis (2005), Eq. (6.21), p. 291; Vallado (2013), Example 6-7,
%   pp. 356-357 (combined maneuver); Tortora & Palli (2019), Sec. 3.8,
%   pp. 72-73.
%
% EXAMPLE
%   figure, lsg.plotPlaneChange(lsg.loadSites());

arguments
    sys
    names (1,:) string = defaultSites(sys, ["Kourou" "Cape Canaveral" "Vandenberg" "Baikonur" "Plesetsk"])
    opts.Altitude (1,1) double {mustBePositive} = 200
    opts.Axes (1,1) matlab.graphics.axis.Axes = gca
end

sys  = lsg.loadSites(sys);
r    = lsg.inclinationRange(sys, names);
iMin = max(r.incMin, r.incMinSafe).';                % NaN (no sector) is ignored
e    = sys.earth;
rp   = e.radius + opts.Altitude;
rGeo = (e.mu / e.omega^2)^(1/3);                   % geostationary radius
v    = sqrt(e.mu / rp);
va   = sqrt(2 * e.mu * rp / (rGeo * (rGeo + rp))); % GTO apogee speed
vGeo = sqrt(e.mu / rGeo);

ax = opts.Axes;
st = style();
styleAxes(ax);

cost = {@(d) lsg.planeChangeDv(v, v, d), @(d) lsg.planeChangeDv(va, va, d), ...
        @(d) lsg.planeChangeDv(va, vGeo, d) - (vGeo - va)};
words = [sprintf("circular orbit, %g km", opts.Altitude), "GTO apogee, alone", ...
         "GTO apogee, with circularization (extra)"];
dashes = ["-" ":" "--"];
xMax = max(70, 10 * ceil(rad2deg(max(iMin)) / 10));  % deg
x = linspace(0, deg2rad(xMax), 2*xMax + 1);
colors = siteColors(numel(names));
for j = 1:3
    plot(ax, rad2deg(x), cost{j}(x), dashes(j), Color=st.ink, LineWidth=1.25, DisplayName=words(j));
end
for k = 1:numel(names)
    for j = 1:3
        plot(ax, rad2deg(iMin(k)), cost{j}(iMin(k)), "o", MarkerSize=6, ...
            MarkerFaceColor=colors(k, :), MarkerEdgeColor=st.ink, HandleVisibility="off");
    end
    plot(ax, NaN, NaN, "o", MarkerSize=6, MarkerFaceColor=colors(k, :), MarkerEdgeColor=st.ink, ...
        DisplayName=sprintf("%s ($%.1f^\\circ$)", texName(names(k)), rad2deg(iMin(k))));
end

xlim(ax, [0 xMax]);  xticks(ax, 0:10:xMax);
xlabel(ax, "lowest inclination of the site = plane change $\Delta i$ to the equator [deg]", ...
    st.text{:}, Color=st.ink);
ylabel(ax, "$\Delta v$ [km/s]", st.text{:}, Color=st.ink);
% Top left is empty: every cost grows with the angle.
legend(ax, st.small{:}, Location="northwest", Box="off", TextColor=st.ink);
end
