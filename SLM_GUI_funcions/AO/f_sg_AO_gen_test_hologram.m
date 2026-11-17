function [holo_phase_out, n, m] = f_sg_AO_gen_test_hologram(app)

% Z0_0    = 1;
% Z1_n1   = 2*rho.*sin(theta);
% Z1_1    = 2*rho.*cos(theta);
% Z2_n2   = sqrt(6)*rho.^2.*sin(theta);
% Z2_0    = sqrt(3)*(2*rho.^2 - 1);
% Z2_2    = sqrt(6)*rho.^2.*cos(2*theta);
% Z3_n3   = sqrt(8)*rho.^3.*sin(3*theta);
% Z3_n1   = sqrt(8)*(3*rho.^3 - 2*rho).*sin(theta);
% Z3_1    = sqrt(8)*(3*rho.^3 - 2*rho).*cos(theta);
% Z3_3    = sqrt(8)*rho.^3.*cos(3*theta);
% Z4_n4   = sqrt(10)*rho.^4.*sin(4*theta);
% Z4_n2   = sqrt(10)*(4*rho.^4 - 3.*rho.^2).*sin(2*theta);
% Z4_0    = sqrt(5)*(6*rho.^4 - 6*rho.^2 + 1);
% Z4_2    = sqrt(10)*(4*rho.^4 - 3.*rho.^2).*cos(2*theta);
% Z4_4    = sqrt(10)*rho.^4.*cos(4*theta);

% generate coordinates
reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
        
phase_diameter = reg1.phase_diameter;      % as the optimizer / AO files (f_sg_gen_zernike_modes)

xlm = linspace(-reg1.SLMm/phase_diameter, reg1.SLMm/phase_diameter, reg1.SLMm);
xln = linspace(-reg1.SLMn/phase_diameter, reg1.SLMn/phase_diameter, reg1.SLMn);

[fX, fY] = meshgrid(xln, xlm);
[theta, rho] = cart2pol( fX, fY );

weight = app.weightEditField.Value;
mode_index = app.ModeindexEditField.Value;

zernike_data = app.ZernikeListTable.Data;
row = find(zernike_data(:,1) == mode_index, 1);   % "Mode index" = the table's idx column, not its row
if isempty(row)
    error('Mode index %d is not in the Zernike table (it lists modes %d to %d)', mode_index, ...
        min(zernike_data(:,1)), max(zernike_data(:,1)));
end
n = zernike_data(row,2);
m = zernike_data(row,3);

[Z_nm, ~, ~] = f_sg_zernike_pol(rho, theta, n, m);
if reg1.zero_outside_phase_diameter
    Z_nm(rho>1) = 0;
end

phase = Z_nm*weight;

phase = angle(exp(1i*(phase))) + pi;

holo_phase_out = app.SLM_blank_phase;
holo_phase_out(reg1.m_idx, reg1.n_idx) = phase;
% convert to 8bit
%phase8bit = round(phase/2/pi*256);
end