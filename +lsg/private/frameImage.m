function img = frameImage(fig, sz)
%FRAMEIMAGE The figure as an RGB image of sz = [width height] pixels.
%
% The figure is printed at twice that size and averaged down in 2-by-2
% blocks of pixels, which smooths the edges. Its layout is that of a
% figure 1.5 times smaller than the frame, set through the paper size: a
% figure window cannot be larger than the screen, a page can.
ppi = get(groot, "ScreenPixelsPerInch");
set(fig, PaperUnits="inches", PaperPositionMode="manual", ...
    PaperPosition=[0 0 sz / 1.5 / ppi]);
img = print(fig, "-RGBImage", "-r" + 3 * ppi);
img = double(img(1:2*sz(2), 1:2*sz(1), :));       % trim to twice the frame size
img = uint8((img(1:2:end, 1:2:end, :) + img(2:2:end, 1:2:end, :) + ...
             img(1:2:end, 2:2:end, :) + img(2:2:end, 2:2:end, :)) / 4);
end
