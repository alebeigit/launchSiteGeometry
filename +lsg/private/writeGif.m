function writeGif(file, frame, n, sz, delay)
%WRITEGIF Animated GIF of n frames that share one palette.
%
% frame(k) returns frame k, an RGB image of sz = [width height] pixels;
% delay is the time per frame [s]. One palette of 256 colors serves every
% frame, so that flat areas do not flicker: white, for the background; the
% 32 most frequent other colors of a sample of frames, exactly, so that
% flat areas (the globe, the shaded safety sectors) keep their color; and 223
% colors fitted to the remaining pixels of the sample. Each pixel takes
% the nearest color of the palette.
sample = 1:ceil(n/8):n;
px = reshape(cell2mat(arrayfun(frame, sample, UniformOutput=false).'), [], 3);
px = px(any(px < 255, 2), :);
[colors, ~, j] = unique(px, "rows");
[~, order] = sort(accumarray(j, 1), "descend");
top = order(1:min(32, end));
flat = double(colors(top, :)) / 255;
rest = px(~ismember(j, top), :);
fitted = zeros(0, 3);
if ~isempty(rest)
    [~, fitted] = rgb2ind(reshape(rest, [], 1, 3), 255 - height(flat), "nodither");
end
map = [flat; fitted; 1 1 1];
% One call writes every frame: appending frame by frame, imwrite maps the
% colors to the palette again.
frames = zeros([flip(sz) 1 n], "uint8");
for k = 1:n
    frames(:, :, 1, k) = nearest(frame(k), map);
end
imwrite(frames, map, file, "gif", LoopCount=Inf, DelayTime=delay);
end

function img = nearest(rgb, map)
% Index image of rgb on map, each pixel on its nearest color (rgb2ind
% bins the colors first, which can move a flat area to a neighbor).
[c, ~, j] = unique(reshape(rgb, [], 3), "rows");
idx = zeros(height(c), 1);
for b = 1:4096:height(c)                           % blocks: distances of 4096 colors at a time
    r = b:min(b + 4095, height(c));
    d = sum((permute(double(c(r, :)), [1 3 2]) - permute(255 * map, [3 1 2])).^2, 3);
    [~, idx(r)] = min(d, [], 2);
end
img = reshape(uint8(idx(j) - 1), size(rgb, 1), size(rgb, 2));
end
