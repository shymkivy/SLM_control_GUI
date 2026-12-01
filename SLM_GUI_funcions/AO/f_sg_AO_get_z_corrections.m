function [AO_phase, AO_corr] = f_sg_AO_get_z_corrections(app, reg1, Z)
% upload new ao to slm_ao_phase if exists

if ~exist('Z', 'var')
    Z = 0;
end
num_points = numel(Z);
z_tol = app.AOcorrZtoleranceEditField.Value;
if isfield(reg1, 'AO_wf') && isstruct(reg1.AO_wf) && isfield(reg1.AO_wf, 'incompatible_msg')
    error(reg1.AO_wf.incompatible_msg);         % old-format AO file (f_sg_AO_compute_wf): not applied silently
end

AO_corr = [1 0];
AO_phase = zeros(sum(reg1.m_idx), sum(reg1.n_idx), num_points);
% the AO image depends only on z: build it once per depth, copy it to the other points at that depth
[~, first_pt, z_grp] = unique(Z(:), 'stable');
y_cache = cell(numel(first_pt), 1);          % fit_fx mode weights per depth
for n_point = 1:num_points
    n_first = first_pt(z_grp(n_point));
    reuse = n_first < n_point;
    temp_phase = AO_phase(:,:,n_point);
    if isfield(reg1, 'AO_wf')
        ao_wf1 = reg1.AO_wf;
        if ~isempty(ao_wf1)
            if isstruct(ao_wf1)
                if isfield(ao_wf1, 'fit_fx')
                    all_modes = ao_wf1.all_modes;
                    AO_wf1 = temp_phase;
                    if ~reuse
                        y_cache{z_grp(n_point)} = nan(numel(ao_wf1.fit_fx), 1);
                    end
                    for n_mode = 1:numel(ao_wf1.fit_fx)
                        if ~isempty(ao_wf1.fit_fx{n_mode})
                            if ~reuse
                                y_w = ao_wf1.fit_fx{n_mode}(Z(n_point));
                                y_cache{z_grp(n_point)}(n_mode) = y_w;
                                AO_wf1 = AO_wf1 + all_modes(:,:,n_mode)*y_w;
                            else
                                y_w = y_cache{z_grp(n_point)}(n_mode);
                            end
                            AO_corr = [AO_corr; n_mode, y_w]; %#ok<AGROW>
                        end
                    end
                    temp_phase = temp_phase + AO_wf1;
                elseif isfield(reg1.AO_wf, 'fit_weights')
                    all_modes = reg1.AO_wf.all_modes;
                    fit_weights = reg1.AO_wf.fit_weights;
                    num_fit = size(fit_weights,2)-1;
                    if num_fit == 1
                        weights = fit_weights(:,2)*Z(n_point);
                    elseif num_fit == 2
                        weights = fit_weights(:,2)*Z(n_point) + fit_weights(:,3);
                    elseif num_fit == 3
                        weights = fit_weights(:,2)*Z(n_point)^2 + fit_weights(:,3)*Z(n_point) + fit_weights(:,4);
                    end
                    if ~reuse
                        AO_wf1 = sum(all_modes .* reshape(weights, 1, 1, []),3);
                    else
                        AO_wf1 = 0;
                    end
                    AO_corr = [fit_weights(:,1), weights];
                    AO_corr(AO_corr(:,2) == 0,:) = [];
                    temp_phase = temp_phase + AO_wf1;
                elseif isfield(reg1.AO_wf, 'Z_corr')
                    % old per-depth format: nothing builds it any more (f_sg_AO_compute_wf marks such files
                    % incompatible); it crashed or reused another depth's AO, so stop instead
                    error('AO correction in the old Z_corr format is not supported: pick another AO correction or None');
                end
            else
                temp_phase = temp_phase + reg1.AO_wf;
            end
        end
    end
    if reuse
        AO_phase(:,:,n_point) = AO_phase(:,:,n_first);
        continue
    end
    temp_phase(~reg1.pupil_mask) = 0;       % Zernikes: 0 outside the pupil, always (12-01)
    AO_phase(:,:,n_point) = temp_phase;
end

end