function img = frameImage(fig, sz)
%FRAMEIMAGE The figure as an RGB image of sz = [width height] pixels.
%
% The figure is printed at twice that size and averaged down in 2-by-2
% blocks of pixels, which smooths the edges; its layout is kept, scaled
% to the frame.
dpi = ceil(2 * 96 * max(sz ./ fig.Position(3:4)));
img = print(fig, "-RGBImage", "-r" + dpi);
img = double(img(1:2*sz(2), 1:2*sz(1), :));       % trim to twice the frame size
img = uint8((img(1:2:end, 1:2:end, :) + img(2:2:end, 1:2:end, :) + ...
             img(1:2:end, 2:2:end, :) + img(2:2:end, 2:2:end, :)) / 4);
end
