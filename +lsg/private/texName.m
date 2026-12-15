function s = texName(s)
%TEXNAME Site names as LaTeX text: special characters escaped.
s = replace(string(s), ["\" "_" "&" "%" "#" "$" "{" "}" "^" "~"], ...
    ["$\backslash$" "\_" "\&" "\%" "\#" "\$" "\{" "\}" "\^{}" "\~{}"]);
end
