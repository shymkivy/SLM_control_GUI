function [SLM_phase, holo_phase, SLM_phase_corr, holo_phase_corr, AO_phase, ao_ignored, n_beyond] = f_sg_xyz_gen_SLM_phase(app, coord, reg1, apply_AO, method, phase_synthesis_disk_method)
% ao_ignored = 1: Apply AO was on but this method can't apply it (global_GS_Meadowlark, several planes); scan setup reports it
% n_beyond: points past the SLM's max deflection (2-pixel grating, |x| or |y| > phase_diameter/4 after the XYZ affine):
% superposition wraps them to the opposite side, LW/NOVO put them at the field edge (scan setup reports it)

% table -> SLM units (f_sg_xyz_coord_to_slm: z compensation at the table z, then the XYZ affine, as AO runs).
% coord_corr: no compensation (Meadowlark GS on several planes, where AO and so compensation is ignored)
coord_corr = f_sg_xyz_coord_to_slm(reg1, coord, false);
coord_corr_zcomp = f_sg_xyz_coord_to_slm(reg1, coord, apply_AO && app.CompensatezCheckBox.Value);
n_beyond = sum(any(abs(coord_corr_zcomp.xyzp(:,1:2)) > reg1.phase_diameter/4, 2));

if ~exist('phase_synthesis_disk_method', 'var')
    phase_synthesis_disk_method = 'global_GS_LW';%  FFT, superposition_LW, global_GS_LW, NOVO_CGH_VarI_LW, NOVO_CGH_VarIEuclid_LW, NOVO_CGH_2PEuclid_LW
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

NovoCGHOptions.HighThreshold = 0.5;
NovoCGHOptions.LowThreshold = 0.1;

if strcmpi(method, 'Superposition')
    
    holo_phase = f_sg_PhaseHologram2(coord_corr_zcomp, reg1);
    
    % add ao corrections
    if apply_AO
        % ao use uncorrected coords
        AO_phase = f_sg_AO_get_z_corrections(app, reg1, coord.xyzp(:,3));
        holo_phase_corr = holo_phase+AO_phase;
    else
        holo_phase_corr = holo_phase;
    end
    
    complex_exp = sum(exp(1i*(holo_phase)).*reshape(coord.W_est,[1 1 numel(coord.W_est)]),3);
    if apply_AO
        complex_exp_corr = sum(exp(1i*(holo_phase_corr)).*reshape(coord_corr.W_est,[1 1 numel(coord_corr.W_est)]),3);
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
            if strcmpi(phase_synthesis_disk_method, 'global_GS_LW')
                Hologram = function_globalGS(System, defocus_cpx, mask_disk);
            elseif strcmpi(phase_synthesis_disk_method, 'superposition_LW')
                Hologram = function_Superposition(System, defocus_cpx, mask_disk);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_VarI_LW')
                Hologram = function_NOVO_CGH_VarI( System, defocus_cpx, mask_disk, 0, NovoCGHOptions);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_VarIEuclid_LW')
                Hologram = function_NOVO_CGH_VarIEuclid(System, defocus_cpx, mask_disk, 0);
            elseif strcmpi(phase_synthesis_disk_method, 'NOVO_CGH_2PEuclid_LW')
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
        if strcmpi(method, 'superposition_LW')
            Hologram = function_Superposition(System, defocus_cpx, mask_all);
        elseif strcmpi(method, 'global_GS_LW')
            Hologram = function_globalGS(System, defocus_cpx, mask_all);
        elseif strcmpi(method, 'NOVO_CGH_VarI_LW')
            Hologram = function_NOVO_CGH_VarI( System, defocus_cpx, mask_all, z_all, NovoCGHOptions);
        elseif strcmpi(method, 'NOVO_CGH_VarIEuclid_LW')
            Hologram = function_NOVO_CGH_VarIEuclid(System, defocus_cpx, mask_all, z_all);
        elseif strcmpi(method, 'NOVO_CGH_2PEuclid_LW')
            Hologram = function_NOVO_CGH_TPEuclid(System, defocus_cpx, mask_all.^2, z_all);
        end
        SLM_phase_corr = Hologram.phase;
    end
    SLM_phase = SLM_phase_corr;
end

end
