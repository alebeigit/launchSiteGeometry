function in = inSector(az, azMin, azMax)
%INSECTOR True where azimuth az lies in the safety sector clockwise from azMin to azMax.
%
% Arrays of compatible sizes, radians. A safety sector whose ends differ by a
% nonzero multiple of 2*pi (e.g. 0 to 360 deg) is the full circle. NaN
% limits (no safety sector listed) and NaN azimuths give false. The ends are widened
% by 1e-6 rad, so that round-off does not put an azimuth at an end outside.

tol = 1e-6;
in  = mod(az - azMin + tol, 2*pi) <= sectorWidth(azMin, azMax) + 2*tol;
end
