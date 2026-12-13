function names = defaultSites(sys, names)
%DEFAULTSITES The sites of names that sys contains, or all its sites if none.
%
% The default site lists of the plots name sites of the bundled data; a
% custom file or struct may not have them.

sites = string(lsg.loadSites(sys).sites.Properties.RowNames).';
names = names(ismember(names, sites));
if isempty(names), names = sites; end
end
