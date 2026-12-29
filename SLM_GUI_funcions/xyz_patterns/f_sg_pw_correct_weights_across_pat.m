function f_sg_pw_correct_weights_across_pat(app)

% zero zero zero is a special location used for zero order block

bd_idx = 999;

if f_sg_pwo_selected(app)
    f_sg_pwo_table(app, 'across');   % the new optimizer (pw_optimizer/); Basic below untouched
    return
end

tab_data_full = app.UIImagePhaseTable.Data;

f_sg_pw_correct_weights_within_pat(app, unique(tab_data_full.Pattern))

tab_data_full = app.UIImagePhaseTable.Data;

%current_idx = max(tab_data_full.Idx(tab_data_full.Idx ~= bd_idx))+1;

reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
% coord_zero.xyzp = [0 0 0];
% coord_zero.weight = 0;
% data_w_zero = f_sg_simulate_intensity(reg1, zeros(reg1.SLMm, reg1.SLMn), coord_zero, app.pointsizeumEditField.Value);

coord_bd.xyzp = [reg1.beam_dump_xy 0];
coord_bd.W_est = 0;
[holo_phase_bd, coord_bd_corr] = f_sg_xyz_gen_holo(coord_bd, reg1);

if reg1.zero_outside_phase_diameter
    holo_phase_bd(~reg1.holo_mask) = 0;
end

% find zeros and remove
beam_dump_idx = f_sg_is_dump(tab_data_full, reg1);
tab_data = tab_data_full(~beam_dump_idx,:);
tab_data_bd = tab_data_full(beam_dump_idx,:);

all_pat = unique(tab_data.Pattern);

% Basic's loop simulates in I_est's units (1P, or 2P with I_est = I^2): targets I_targ1P in those units (B4 / M6);
% I_est (from within) is the real spot (x PW), so level = real / target and the loop's targets ÷ PW again (not M7)
est_2p = logical(app.I_estI22PCheckBox.Value);
I_t = tab_data.I_targ;
if app.I_targI22PCheckBox.Value
    I_t = sqrt(I_t);
end
I_t = I_t.^(1 + est_2p);
I_norm = tab_data.I_est./I_t;

[~, min_pow_idx] = min(I_norm);

% need to adjust by targets and 

tab_data_target = tab_data;
I_targ_all = ones(numel(I_norm),1)*I_norm(min_pow_idx).*I_t;

power_corr = f_sg_pw_factor(reg1, [tab_data.X, tab_data.Y], false(height(tab_data), 1), est_2p);
tab_data_target_pre_corr = tab_data_target;
%tab_data_target_pre_corr.I_targ = tab_data_target.I_targ./power_corr;
%tab_data_target_pre_corr.I_targ = I_targ_all./power_corr;
I_targ_corr = I_targ_all./power_corr;

new_row_bd = f_sg_initialize_tabxyz(app, 1);
new_row_bd.X = reg1.beam_dump_xy(1);
new_row_bd.Y = reg1.beam_dump_xy(2);

num_pat = numel(all_pat);

wb = f_waitbar_initialize(app, 'Correcting weights across pat...');
for n_pat = 1:num_pat
    curr_pat = all_pat(n_pat);
    idx1 = tab_data_target_pre_corr.Pattern == curr_pat;
    tab_pat = tab_data_target_pre_corr(idx1,:);
    %I_targ_corr

    coord.xyzp = [tab_pat.X tab_pat.Y tab_pat.Z];
    coord.W_est = tab_pat.W_est;

    [holo_phase, coord_corr] = f_sg_xyz_gen_holo(coord, reg1);
    holo_phase = f_sg_zero_outside_pupil(holo_phase, reg1, abs(coord_corr.xyzp(:,3)) > 1e-9);   % targets with depth (12-01, as uploads)
    
    if reg1.zero_outside_phase_diameter
        for n_ph = 1:numel(coord.W_est)
            holo1 = holo_phase(:,:,n_ph);
            holo1(~reg1.holo_mask) = 0;
            holo_phase(:,:,n_ph) = holo1;
        end
    end

    I_target = I_targ_corr(idx1);
    w_out = f_sg_optimize_phase_w_bd(app, holo_phase, holo_phase_bd, coord_corr, coord_bd_corr, I_target, app.PlotwoptimizationCheckBox.Value);
    
    % Basic optimizes W only (an older theta would not fit); W < 0 (M2) -> |W|, theta pi: uploads refuse W < 0
    [tab_pat.W_est, tab_pat.theta] = f_sg_w_nonneg(w_out.w_final, zeros(height(tab_pat), 1));
    tab_pat.I_est = w_out.I_final;
    
    pat_bd_idx = tab_data_bd.Pattern == curr_pat;
    [w_bd, th_bd] = f_sg_w_nonneg(w_out.wbd_final, 0);
    if w_bd <= 1e-6 * max(abs(w_out.w_final))            % the most demanding pattern: no excess light, no dump row
        tab_data_bd(pat_bd_idx,:) = [];
    else
        if ~sum(pat_bd_idx)
            new_row_bd.Pattern = curr_pat;
            new_row_bd.Idx = bd_idx;
            tab_data_bd = [tab_data_bd; new_row_bd];
        end
        pat_bd_idx = tab_data_bd.Pattern == curr_pat;
        tab_data_bd(pat_bd_idx,:).W_est = w_bd;
        tab_data_bd(pat_bd_idx,:).theta = th_bd;
        tab_data_bd(pat_bd_idx,:).I_est = w_out.Ibd_final;
    end

    tab_data(tab_data.Pattern == curr_pat,:) = tab_pat;
    f_waitbar_update(wb, n_pat/num_pat, 'Correcting weights across pat...');
end
f_waitbar_close(wb);

tab_data_full2 = [tab_data; tab_data_bd];

tab_data_full3 = sortrows(tab_data_full2,'Idx');

power_corr = f_sg_pw_factor(reg1, [tab_data_full3.X, tab_data_full3.Y], f_sg_is_dump(tab_data_full3, reg1), est_2p);

tab_data_full4 = tab_data_full3;
tab_data_full4.I_est = tab_data_full3.I_est .* power_corr;

app.UIImagePhaseTable.Data = tab_data_full4;

end