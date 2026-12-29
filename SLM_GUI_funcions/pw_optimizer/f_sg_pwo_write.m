function f_sg_pwo_write(app, in, res)
% Every point-weight optimizer's result into the XYZ table, one way (MATLAB_XYZ_SYNC_PLAN.md R3): for in.rows (across:
% their targets) W_est >= 0 with theta (f_sg_w_nonneg: W < 0 -> |W|, theta + pi), I_est = the real spot = res.pt x PW
% in res.pt's units (res.units_2p; f_sg_pw_factor, dump rows x 1). Across: the old dump rows replaced by one per group
% from res.dumps (group, W, theta, energy) at the region's beam dump (Idx 999, Z 0), none where W ~ 0 (the most
% demanding group), their I_targ = W^2 (W^4 with the I_targ 2P box): the light each takes, linked to its W like any
% row and never a target; rows sorted by Idx.
tab = in.tab;
k = true(numel(in.rows), 1);
if strcmp(in.mode, 'across')
    k = ~in.dump;                                            % the old dump rows: replaced below
end
keep = in.rows(k);
[tab.W_est(keep), tab.theta(keep)] = f_sg_w_nonneg(res.w(k), res.theta(k));
tab.I_est(keep) = res.pt(k) .* f_sg_pw_factor(in.reg1, in.xyzp(k, :), in.dump(k), res.units_2p);
if strcmp(in.mode, 'across')
    tab(in.rows(in.dump), :) = [];
    bd_xy = in.reg1.beam_dump_xy;
    for d = 1:numel(res.dumps)
        dd = res.dumps(d);
        w_g = res.w(in.groups == dd.group & ~in.dump);
        [w_bd, th_bd] = f_sg_w_nonneg(dd.W, dd.theta);
        if w_bd <= 1e-6 * max(abs(w_g))                      % no excess light: no dump row
            continue
        end
        new_row = f_sg_initialize_tabxyz(app, 1);
        new_row.Idx = 999;
        new_row.Pattern = dd.group;
        new_row.X = bd_xy(1);
        new_row.Y = bd_xy(2);
        new_row.I_targ = w_bd ^ (2 * (1 + logical(app.I_targI22PCheckBox.Value)));   % the light it takes, by the rule

        new_row.W_est = w_bd;
        new_row.theta = th_bd;
        new_row.I_est = dd.energy;                           % dump rows: no PW
        tab = [tab; new_row(:, tab.Properties.VariableNames)]; %#ok<AGROW>
    end
    tab = sortrows(tab, 'Idx');
end
app.UIImagePhaseTable.Data = tab;
end
