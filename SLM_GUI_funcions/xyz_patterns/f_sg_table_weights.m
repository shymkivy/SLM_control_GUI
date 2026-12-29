function W = f_sg_table_weights(W_est, I_targ1P, where)
% The weight of each target for a hologram = the table's W_est (12-13: the optimizers' result reaches uploads and
% scans; was always recomputed as sqrt(I_targ1P), so optimized weights and the beam-dump weight were never used).
% Rows whose W_est is not sqrt(I_targ1P) (optimized, typed, or stale after the 2P box changed) are said once.
% Set I_targ = 1 puts every row back on the rule; editing I_targ puts that row back (f_sg_tab_val_changed).
W = W_est(:);
if any(~isfinite(W)) || any(W < 0)
    error('%s: W_est must be finite and >= 0 (rows %s); type its I_targ (or Set I_targ = 1)', where, mat2str(find(~isfinite(W) | W < 0)'));
end
rule = sqrt(I_targ1P(:));
n_off = sum(abs(W - rule) > 1e-9 * max(1, rule));
if n_off
    fprintf('%s: %d of %d target(s) use their W_est (optimized / typed), not sqrt(I_targ); type I_targ (or Set I_targ = 1) to use the rule\n', ...
        where, n_off, numel(W));
end
end
