function s = style()
%STYLE Colors and text settings shared by every figure of the library.
%
% A pastel ramp from sage through teal to navy, light to dark (teal(1, :)
% to teal(6, :)), whose hue turns as it darkens so that neighboring shades
% stay apart; coral for the quantity a figure points at; a dark slate for
% text, arrows and reference lines; gray for coastlines and guides. Every
% text is LaTeX.

s.teal   = [168 201 140; 104 170 148; 58 138 140; 42 103 136; 33 66 107; 20 30 58] / 255;
s.accent = [214 128 96] / 255;                          % coral
s.ink    = [0.13 0.16 0.20];                            % dark slate
s.gray   = [0.62 0.65 0.68];
s.globe  = [0.965 0.97 0.97];                           % Earth's surface
s.text   = {"Interpreter", "latex", "FontSize", 10};    % labels
s.small  = {"Interpreter", "latex", "FontSize", 9};     % legends, annotations
end
