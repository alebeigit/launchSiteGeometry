function styleAxes(ax)
%STYLEAXES Minimal 2D axes: LaTeX tick labels, outward ticks, faint grid.
s = style();
hold(ax, "on");  box(ax, "off");  grid(ax, "on");
set(ax, TickLabelInterpreter="latex", FontSize=9, TickDir="out", LineWidth=0.5, ...
    XColor=s.ink, YColor=s.ink, GridColor=s.ink, GridAlpha=0.08);
end
