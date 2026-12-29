function [tab_data, int_all] = f_sg_update_table_intensity(app, curr_pat_all)

tab_data = app.UIImagePhaseTable.Data;

if ~exist('curr_pat_all', 'var')
    curr_pat_all = unique(app.UIImagePhaseTable.Data.Pattern);
end

reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
reg1 = f_sg_get_reg_extra_deets(reg1);
measure = f_sg_spot_measure(app);

%coord_zero.xyzp = [0 0 0];
%coord_zero.weight = 0;
%data_w_zero = f_sg_simulate_intensity(reg1, zeros(reg1.SLMm, reg1.SLMn), coord_zero, app.pointsizeumEditField.Value);

int_all = cell(numel(curr_pat_all),1);

num_pat = numel(curr_pat_all);

not_rule = [];                                               % Incoherent on optimized / typed W: said once below
wb = f_waitbar_initialize(app, 'Updating power...');
for n_pat = 1:num_pat
    curr_pat = curr_pat_all(n_pat);
    
    tab_data_pat = tab_data(tab_data.Pattern == curr_pat,:);
    % if sum(isnan(tab_data_pat.W_est))
    %     w_use = tab_data_pat.W_set;
    % else
    %     w_use = tab_data_pat.W_est;
    % end
    %w_use = tab_data_pat.W_est;
    %tab_data_pat.W_est = w_use./sum(w_use);
    
    coord.idx = tab_data_pat.Idx;
    coord.xyzp = [tab_data_pat.X, tab_data_pat.Y, tab_data_pat.Z];
    coord.I_targ = tab_data_pat.I_targ;
    if app.I_targI22PCheckBox.Value
        coord.I_targ1P = sqrt(coord.I_targ);
    else
        coord.I_targ1P = coord.I_targ;
    end
    coord.W_est = tab_data_pat.W_est;
    if ismember('theta', tab_data_pat.Properties.VariableNames)
        coord.theta = tab_data_pat.theta;                    % the hologram as uploaded (f_sg_get_coords)
    end

    coord_corr = f_sg_coord_correct(reg1, coord);
    meas_pat = measure;
    if strcmp(measure, 'incoherent') && isfield(coord, 'theta') && any(coord.theta ~= 0)
        meas_pat = 'field';                                  % optimized phases only mean something coherently
        fprintf('Estimate: pattern %g has optimized phases (theta): measured by Centre field, not Incoherent\n', curr_pat);
    end

    if strcmp(meas_pat, 'incoherent')                        % a formula: no hologram, instant (W^2 shares)
        % W off the rule and not the Incoherent optimizer's (W^2 ~ I_targ1P / (aperture x PW)): an optimizer's or typed
        tg = ~f_sg_is_dump(tab_data_pat, reg1);
        rule = sqrt(coord.I_targ1P);
        if any(abs(coord.W_est(tg) - rule(tg)) > 1e-9 * max(1, rule(tg)))
            ap = f_sg_incoherent_aperture(reg1, coord_corr.xyzp, ...
                f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value), reg1.zero_outside_phase_diameter);
            r = coord.W_est(tg) .^ 2 ./ (coord.I_targ1P(tg) ./ (ap(tg) .* f_sg_pw_factor(reg1, coord.xyzp(tg, :), ...
                false(sum(tg), 1), false)));
            if ~(all(isfinite(r)) && max(r) - min(r) <= 1e-6 * max(r))
                not_rule(end + 1) = curr_pat; %#ok<AGROW>
            end
        end
        intens_sim =f_sg_incoherent_light(reg1, coord_corr.xyzp, coord.W_est .^ 2, ...
            f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value), reg1.zero_outside_phase_diameter, ...
            app.I_estI22PCheckBox.Value);
    else
    [SLM_phase, ~, ~, ~, ~] = f_sg_xyz_gen_SLM_phase(app, coord, reg1, 0, app.XYZpatalgotithmDropDown.Value);

    if reg1.zero_outside_phase_diameter
        SLM_phase(~reg1.holo_mask) = 0;
    end

    if strcmp(meas_pat, 'field')                             % Centre field: no point size, no FFT (f_sg_pwo_model)
        m = f_sg_pwo_model(reg1, coord_corr.xyzp, f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value), ...
                           0, reg1.zero_outside_phase_diameter, 'field');
        intens_sim = f_sg_pwo_spot_light(m, SLM_phase, app.I_estI22PCheckBox.Value);
    else
    data_w = f_sg_simulate_intensity(reg1, SLM_phase, coord_corr, f_sg_um_to_slm_units(reg1, app.pointsizeumEditField.Value), app.UsegaussianbeamampCheckBox.Value, app.I_estI22PCheckBox.Value, app.PlotestimationCheckBox.Value);

    intens_sim = data_w.pt_mags;%/data_w_zero.pt_mags;
    end
    end
    % Apply PW: x the map in I_est's units (1P / 2P), dump rows x 1 (as the optimizers)
    intens_corr = f_sg_pw_factor(reg1, coord.xyzp, f_sg_is_dump(tab_data_pat, reg1), app.I_estI22PCheckBox.Value);
    
    tab_data_pat.I_est = intens_sim.*intens_corr;
    
    int_all{n_pat} = tab_data_pat.I_est;
    tab_data(tab_data.Pattern == curr_pat,:) = tab_data_pat;
    %fprintf('pat %d; zero ord intens = %.3f\n', curr_pat, data_w.zero_ord_mag)
    f_waitbar_update(wb, n_pat/num_pat, 'Updating power...');
end
f_waitbar_close(wb);
if ~isempty(not_rule)
    fprintf(['Estimate (Incoherent): pattern(s) %s have optimized or typed W: Incoherent ignores interference, which ' ...
             'an optimizer''s W compensate; judge them with Disk or Centre field\n'], strjoin(string(not_rule), ', '));
end

app.UIImagePhaseTable.Data = tab_data;

end