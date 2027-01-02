function [SLM_phase, holo_phase, SLM_phase_corr, holo_phase_corr, AO_phase, ao_ignored, n_beyond] = f_sg_xyz_gen_SLM_phase(app, coord, reg1, apply_AO, method, phase_synthesis_disk_method)
% ao_ignored = 1: Apply AO was on but this method can't apply it (global_GS_Meadowlark, several planes); scan setup reports it
% n_beyond: points past the SLM's max deflection (2-pixel grating, |x| or |y| > phase_diameter/4 after the XYZ affine):
% superposition wraps them to the opposite side, LW/NOVO put them at the field edge (scan setup reports it)

% table -> SLM units (f_sg_xyz_coord_to_slm: z compensation at the table z, then the XYZ affine, as AO runs).
% coord_corr: no compensation (Meadowlark GS on several planes, where AO and so compensation is ignored)
coord_corr = f_sg_xyz_coord_to_slm(reg1, coord, false);
coord_corr_zcomp = f_sg_xyz_coord_to_slm(reg1, coord, apply_AO && app.CompensatezCheckBox.Value);
n_beyond = sum(any(abs(coord_corr_zcomp.xyzp(:,1:2)) > reg1.phase_diameter/4, 2));
% pupil rule (12-01, as Python): defocus and Zernikes are defined for rho <= 1 only. A target with depth (z on the
% SLM ~= 0, after Compensate z + offset + affine; zero-order points stay 0) or with AO is 0 outside the pupil
% (f_sg_zero_outside_pupil) whatever the region box: per target before the sum (superposition), or the whole
% pattern when the method optimises all targets together. x/y-only targets keep their grating outside.
has_depth = abs(coord_corr_zcomp.xyzp(:,3)) > 1e-9;
% 01-01 (master, as Python core/pipeline._method_targets): the methods that balance the spots themselves aim at
% I_targ1P / PW with Apply PW on (the SLM's fall-off after the hologram is made; beam-dump rows x 1); superposition
% keeps W_est (its optimizers compensate PW). Before 01-01 they got I_targ1P without PW.
self_balancing = any(strcmpi(method, {'global_GS_Meadowlark', 'global_GS_WallerLab', 'NOVO_CGH_VarI_WallerLab', ...
    'NOVO_CGH_VarIEuclid_WallerLab', 'NOVO_CGH_2PEuclid_WallerLab'}));
if self_balancing && isfield(reg1, 'pw_corr_data') && ~isempty(reg1.pw_corr_data)
    is_dump = false(size(coord.xyzp, 1), 1);
    if isfield(coord, 'idx')                    % as f_sg_is_dump: Idx 999 at the region's beam dump, Z = 0
        bd = reg1.beam_dump_xy;
        is_dump = coord.idx(:) == 999 & coord.xyzp(:,1) == bd(1) & coord.xyzp(:,2) == bd(2) & coord.xyzp(:,3) == 0;
    end
    pw = f_sg_pw_factor(reg1, coord.xyzp, is_dump, false);
    if any(~(pw > 0))
        error('Apply PW: the PW factor must be > 0 at every target (check the point-weight map)');
    end
    coord_corr.I_targ1P = coord_corr.I_targ1P(:) ./ pw(:);
    coord_corr_zcomp.I_targ1P = coord_corr_zcomp.I_targ1P(:) ./ pw(:);
    fprintf('Apply PW: %s aims at I_targ / PW\n', method);
end
% theta (Phases + weights, the table's column): used by Superposition and replaces random_superposition's random
% phases (as Python); the joint methods set their own phases, so it is ignored there (said)
has_theta = isfield(coord, 'theta') && any(coord.theta(:) ~= 0);
if has_theta && ~any(strcmpi(method, {'Superposition', 'random_superposition'}))
    fprintf('XYZ method %s sets its own phases: the table''s theta (Phases + weights) is not used\n', method);
end

if ~exist('phase_synthesis_disk_method', 'var')
    phase_synthesis_disk_method = 'global_GS_WallerLab';%  FFT, random_superposition_WallerLab, global_GS_WallerLab, NOVO_CGH_VarI_WallerLab, NOVO_CGH_VarIEuclid_WallerLab, NOVO_CGH_2PEuclid_WallerLab
end

holo_phase = [];
holo_phase_corr = [];
AO_phase = [];
ao_ignored = 0;

defocus_phase = f_sg_DefocusPhase2(reg1);

% Waller Lab params
System.Nx = reg1.SLMm;
System.Ny = reg1.SLMn;
System.verbose=0;           % 1 or 0    Set this value to 1 to display activity, 0 otherwise
System.useGPU = 0;          % 1 or 0    Use GPU to accelerate computation. Effective when Nx, Ny is large (e.g. 600*800).
System.maxiter = 50;        % int       Number of iterations (for all methods explored)
System.GSoffset = 0;%0.01;     % float>0   Regularization constant to allow low light background in 3D Gerchberg Saxton algorithms

System.source = f_sg_get_beam_amp(reg1, app.UsegaussianbeamampCheckBox.Value);
% 12-30: the result is 0 outside the pupil (targets with depth, AO, or Zero outside phase diameter): GS / NOVO / the
% Make disks hologram then optimise with the beam cut there too, else their design uses outside light the zeroing
% sends to the zero order (benchmark: NOVO VarI disks 26 -> 3-6 %, GS 29-39 -> 15-30 % within-disk variation; as the
% 2023 f_sg_get_beam_amp did). f_sg_get_beam_amp stays the full beam for the simulations.
if any(has_depth) || apply_AO || reg1.zero_outside_phase_diameter
    System.source = System.source .* reg1.pupil_mask;
end

NovoCGHOptions.HighThreshold = 0.5;
NovoCGHOptions.LowThreshold = 0.1;

if strcmpi(method, 'Superposition') || strcmpi(method, 'random_superposition')
    
    holo_phase = f_sg_PhaseHologram2(coord_corr_zcomp, reg1);

    % random_superposition (12-01): a fixed random phase per target from ops.random_superposition_seed; positions and
    % |weights| unchanged, only the targets' relative phases (spreads the uneven spots / ghosts of the all-in-phase sum)
    W = coord.W_est(:);
    W_corr = coord_corr.W_est(:);
    if has_theta                                                 % Phases + weights: each spot's own phase
        W = W.*exp(1i*coord.theta(:));
        W_corr = W_corr.*exp(1i*coord.theta(:));
    elseif strcmpi(method, 'random_superposition')
        if ~isfield(app.SLM_ops, 'random_superposition_seed')
            error('random_superposition: ops.random_superposition_seed missing (set it in f_SLM_default_ops.m)');
        end
        theta = f_sg_random_target_phases(numel(W), app.SLM_ops.random_superposition_seed);
        W = W.*exp(1i*theta);
        W_corr = W_corr.*exp(1i*theta);
    end
    
    % add ao corrections
    if apply_AO
        % ao use uncorrected coords
        AO_phase = f_sg_AO_get_z_corrections(app, reg1, coord.xyzp(:,3));
        holo_phase_corr = f_sg_zero_outside_pupil(holo_phase+AO_phase, reg1);     % with AO every target: 0 outside
    end
    holo_phase = f_sg_zero_outside_pupil(holo_phase, reg1, has_depth);             % targets with depth: 0 outside
    if ~apply_AO
        holo_phase_corr = holo_phase;
    end
    
    complex_exp = sum(exp(1i*(holo_phase)).*reshape(W,[1 1 numel(W)]),3);
    if apply_AO
        complex_exp_corr = sum(exp(1i*(holo_phase_corr)).*reshape(W_corr,[1 1 numel(W_corr)]),3);
    else
        complex_exp_corr = complex_exp;
    end

    if app.MakedisksCheckBox.Value
        
        coord_zero.xyzp = [0, 0, 0];
        coord_zero.I_targ1P = 1;

        mask_disk = f_sg_xyz_make_pt_image(reg1, coord_zero, app.MakedisksCheckBox.Value, f_sg_um_to_slm_units(reg1, app.DiskradiusumEditField.Value));

        defocus_cpx = exp(-1i*zeros(reg1.SLMm, reg1.SLMn));

        if strcmpi(phase_synthesis_disk_method, 'FFT')
            complex_disk = fftshift(ifft2(ifftshift(sqrt(mask_disk).*exp(1i*2*pi*randn(reg1.SLMm, reg1.SLMn)))));
        else
            if strcmpi(phase_synthesis_disk_method, 'global_GS_WallerLab')
                Hologram = function_globalGS(System, defocus_cpx, mask_disk);
            elseif strcmpi(phase_synthesis_disk_method, 'random_superposition_WallerLab')
                Hologram = function_Superposition(System, defocus_cpx, mask_disk);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_VarI_WallerLab')
                Hologram = function_NOVO_CGH_VarI( System, defocus_cpx, mask_disk, 0, NovoCGHOptions);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_VarIEuclid_WallerLab')
                Hologram = function_NOVO_CGH_VarIEuclid(System, defocus_cpx, mask_disk, 0);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_2PEuclid_WallerLab')
                Hologram = function_NOVO_CGH_TPEuclid(System, defocus_cpx, mask_disk.^2, 0);
            end
            %phase_disk = Hologram.phase;
            complex_disk = Hologram.hologram;
        end
        %im_amp = abs(fftshift(fft2(complex_disk)).^2);

        %complex_exp2 = exp(1i*angle(complex_exp)).*complex_disk;
        complex_exp = complex_exp.*complex_disk;
        
        %[im_amp, x_coord, y_coord] = f_sg_compute_holo_fft(reg1, angle(complex_exp2), 0, [], 1);
        %figure; imagesc(im_amp)

        %complex_exp = complex_exp.*exp(1i*phase_disk);
        if apply_AO
            complex_exp_corr = complex_exp_corr.*complex_disk;
            %complex_exp_corr = complex_exp_corr.*exp(1i*phase_disk);
        else
            complex_exp_corr = complex_exp;
        end
        
        
    end
    
    SLM_phase = angle(complex_exp);
    if apply_AO
        SLM_phase_corr = angle(complex_exp_corr);
    else
        SLM_phase_corr = SLM_phase;
    end
    if app.MakedisksCheckBox.Value
        % the disk field spans the whole SLM (it undoes the per-target zeroing): with any target with depth / AO,
        % the whole pattern is 0 outside the pupil (as the joint methods)
        if any(has_depth)
            SLM_phase = f_sg_zero_outside_pupil(SLM_phase, reg1);
        end
        if any(has_depth) || apply_AO
            SLM_phase_corr = f_sg_zero_outside_pupil(SLM_phase_corr, reg1);
        end
    end

elseif strcmpi(method, 'global_GS_Meadowlark')
    % GS optimises all planes together, so z-dependent AO can't go in. One plane: AO is one pupil phase for that
    % depth, added after GS (as superposition does per point). Several planes: AO ignored (ao_ignored; scan setup says so)
    n_planes = numel(unique(coord_corr_zcomp.xyzp(:,3)));
    if apply_AO && n_planes == 1
        SLM_phase = f_sg_xyz_gen_holo_MGS(app, coord_corr_zcomp, reg1);
        AO_phase = f_sg_AO_get_z_corrections(app, reg1, coord.xyzp(:,3));
        SLM_phase_corr = angle(exp(1i*(SLM_phase + AO_phase(:,:,1))));
    else
        ao_ignored = double(apply_AO);
        SLM_phase = f_sg_xyz_gen_holo_MGS(app, coord_corr, reg1);
        SLM_phase_corr = SLM_phase;
    end
    % joint optimisation: the whole pattern 0 outside the pupil if any target has depth (or AO went in)
    if any(has_depth)
        SLM_phase = f_sg_zero_outside_pupil(SLM_phase, reg1);
    end
    if any(has_depth) || (apply_AO && ~ao_ignored)
        SLM_phase_corr = f_sg_zero_outside_pupil(SLM_phase_corr, reg1);
    end
else
    
    % make input image from points
    mask_all = f_sg_xyz_make_pt_image(reg1, coord_corr_zcomp, app.MakedisksCheckBox.Value, f_sg_um_to_slm_units(reg1, app.DiskradiusumEditField.Value));
    
    % make defocus 
    
    z_all = unique(coord_corr_zcomp.xyzp(:,3));
    num_z = numel(z_all);
    %defocus_phase = f_sg_DefocusPhase(reg_params);
    
    defocus_cpx = complex(zeros(reg1.SLMm, reg1.SLMn, num_z));
    
    if apply_AO
        AO_phase = f_sg_AO_get_z_corrections(app, reg1, coord.xyzp(:,3));
    end

    for n_z=1:num_z
        defocus_phase_z = z_all(n_z)*1e-6.*defocus_phase;
        if apply_AO
            % AO_phase is per point (table order): use a point on this plane (AO depends only on z)
            idx_pt = find(coord_corr_zcomp.xyzp(:,3) == z_all(n_z), 1);
            defocus_phase_z = defocus_phase_z+AO_phase(:,:,idx_pt);
        end
        % negative because Waller algorithm divides later
        defocus_cpx(:,:,n_z) = exp(-1i*defocus_phase_z);
    end

    %figure; imagesc(mask_all(:,:,1))
    %figure; imagesc(angle(defocus_cpx(:,:,1)))
    
    

    if strcmpi(method, 'global_GS')

        amp_fac = siz*siz;
    
        % stragegy 1 is to make points holograms, then multiply by disk holo
        complex_pts = fftshift(ifft2(ifftshift(mask_all(:,:,1))));
        complex_disk = fftshift(ifft2(ifftshift(mask_disk)));
        complex1 = complex_pts.*complex_disk*amp_fac;
        
        % strategy 2 is make disks at start
        complex2 = fftshift(ifft2(ifftshift(mask_all)));
        
        % visualize the phases
        n_z = 1;
        figure; imagesc(abs(complex1(:,:,n_z)))
        figure; imagesc(abs(complex2(:,:,n_z)))
        figure; imagesc(angle(complex1(:,:,n_z)))
        figure; imagesc(angle(complex2(:,:,n_z)))
        
        % visualize the disks
        n_z = 1;
        figure(); imagesc(abs(fftshift(fft2(complex1(:,:,n_z)))))
        figure(); imagesc(abs(fftshift(fft2(complex2(:,:,n_z)))))
        
        figure(); imagesc(abs(fftshift(fft2(complex_disk))))
        figure(); imagesc(abs(fftshift(fft2(complex_pts(:,:,n_z)))))

    else
        if strcmpi(method, 'random_superposition_WallerLab')
            Hologram = function_Superposition(System, defocus_cpx, mask_all);
        elseif strcmpi(method, 'global_GS_WallerLab')
            Hologram = function_globalGS(System, defocus_cpx, mask_all);
        elseif strcmpi(method, 'NOVO_CGH_VarI_WallerLab')
            Hologram = function_NOVO_CGH_VarI( System, defocus_cpx, mask_all, z_all, NovoCGHOptions);
        elseif strcmpi(method, 'NOVO_CGH_VarIEuclid_WallerLab')
            Hologram = function_NOVO_CGH_VarIEuclid(System, defocus_cpx, mask_all, z_all);
        elseif strcmpi(method, 'NOVO_CGH_2PEuclid_WallerLab')
            Hologram = function_NOVO_CGH_TPEuclid(System, defocus_cpx, mask_all.^2, z_all);
        end
        SLM_phase_corr = Hologram.phase;
    end
    % joint optimisation: the whole pattern 0 outside the pupil if any target has depth or AO (in the defocus stack)
    if any(has_depth) || apply_AO
        SLM_phase_corr = f_sg_zero_outside_pupil(SLM_phase_corr, reg1);
    end
    SLM_phase = SLM_phase_corr;
end

end
