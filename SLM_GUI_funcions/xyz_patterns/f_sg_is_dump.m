function is_dump = f_sg_is_dump(tab_data, reg1)
% Beam-dump rows of an XYZ table: Idx 999 (what the optimizers write) at the region's beam_dump_xy with Z = 0
% (MATLAB_XYZ_SYNC_PLAN.md R2 / B7: one rule; 12-29 the Idx too, so a target placed at the dump stays a target).
bd = reg1.beam_dump_xy;
is_dump = tab_data.Idx == 999 & tab_data.X == bd(1) & tab_data.Y == bd(2) & tab_data.Z == 0;
end
