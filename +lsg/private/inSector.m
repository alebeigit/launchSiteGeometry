function in = inSector(az, azMin, azMax)
%INSECTOR True where azimuth az lies in the sector clockwise from azMin to azMax.
%
% Arrays of compatible sizes, radians. A sector whose ends differ by a
% nonzero multiple of 2*pi (e.g. 0 to 360 deg) is the full circle. NaN
% limits (no sector listed) give false.

width = mod(azMax - azMin, 2*pi);
width(width == 0 & azMax ~= azMin) = 2*pi;
in = mod(az - azMin, 2*pi) <= width;
end
