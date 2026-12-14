function label = arrow(ax, o, d, L, name, latex)
%ARROW Arrow of length L from point o along unit vector d, named at its tip.
tip = o + 1.15 * L * d;
quiver3(ax, o(1), o(2), o(3), L*d(1), L*d(2), L*d(3), 0, Color=style().ink, LineWidth=1, MaxHeadSize=0.4);
label = text(ax, tip(1), tip(2), tip(3), name, latex{:});
end
