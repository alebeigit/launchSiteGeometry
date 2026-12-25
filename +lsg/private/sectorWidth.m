function width = sectorWidth(azMin, azMax)
%SECTORWIDTH Width of the safety sector clockwise from azMin to azMax, in [0, 2*pi].
%
% Arrays of compatible sizes, radians. Ends that differ by a nonzero
% multiple of 2*pi (e.g. 0 to 360 deg) give the full circle, 2*pi.

width = mod(azMax - azMin, 2*pi);
width(width == 0 & azMax ~= azMin) = 2*pi;
end
