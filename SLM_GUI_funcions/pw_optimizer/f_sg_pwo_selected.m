function opt = f_sg_pwo_selected(app)
% The Optimizer dropdown (OptimizerDropDown) as 'incoherent', 'basic' or 'phases'. No dropdown or any other value is
% an error (12-29: a renamed dropdown silently ran Basic). Basic measures spots by Disk only (its loop is MATLAB's,
% unchanged): with EI Method = Centre field it is refused (EI Method Incoherent: it uses Disk, said by f_sg_pw_basic).
if ~isprop(app, 'OptimizerDropDown')
    error('The app has no Optimizer dropdown (OptimizerDropDown): check its name in App Designer');
end
val = app.OptimizerDropDown.Value;
names = {'Incoherent', 'Basic', 'Phases + weights'};
keys = {'incoherent', 'basic', 'phases'};
k = find(strcmp(val, names));                                % an empty dropdown's Value is {}: no match
if ~ischar(val) || isempty(k)
    error('Optimizer dropdown: no valid choice (Incoherent, Basic or Phases + weights): check its Items');
end
opt = keys{k};
if strcmp(opt, 'basic') && strcmp(f_sg_spot_measure(app), 'field')
    error('Basic measures spots by Disk only: set EI Method to Disk, or use Phases + weights');
end
end
