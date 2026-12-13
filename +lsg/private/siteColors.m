function c = siteColors(n)
%SITECOLORS n colors along the teal ramp, light to dark, in list order (n-by-3 RGB).
%
% The default site lists run from the equator poleward, so the shade
% darkens with latitude. The palest end is left out: too faint on white.

teal = style().teal;
c = interp1(1:6, teal, linspace(1.2, 6, n));
end
