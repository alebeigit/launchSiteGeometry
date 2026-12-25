function az = sectorAzimuths(azMin, azMax)
%SECTORAZIMUTHS Azimuths from azMin clockwise to azMax, in [0, 2*pi], both ends included.
%
% Scalars, radians. A safety sector that runs through North is in two pieces,
% with a NaN between them, so that a curve drawn over az breaks there.
% NaN when the site has no safety sector.

az = NaN;
if isnan(azMin), return, end
a  = mod(azMin, 2*pi);
b  = a + sectorWidth(azMin, azMax);
az = linspace(a, min(b, 2*pi), 361);
if b > 2*pi
    az = [az, NaN, linspace(0, b - 2*pi, 361)];
end
end
