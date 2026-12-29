function f = f_sg_pw_factor(reg1, xy, is_dump, two_photon)
% The point-weight (PW) factor at each row (Apply PW: a real spot = the simulated one x PW at its x, y; Python
% core/holography/spot_measure.pw_factor). In the units of the value it scales: 1P (I_targ1P, a 1P I_est) or 2P
% (two_photon: a 2P I_est), whatever PW sqrt 2P made the map (on: a 1P map, off: the measured 2P one). Beam-dump rows
% (is_dump) 1, as the optimizers treat them. No map loaded (Apply PW off): ones.
f = f_sg_apply_xy_power_corr(reg1.pw_corr_data, xy(:, 1:2));
if ~isempty(reg1.pw_corr_data)
    k = 1 + logical(two_photon);
    if ~reg1.pw_corr_data.pw_params.do_sqrt
        k = k / 2;
    end
    f = f .^ k;
end
f(logical(is_dump(:))) = 1;
end
