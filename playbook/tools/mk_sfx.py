import subprocess,numpy as np,wave,os
S='/tmp/mw3/snd/'
clips=[
# footsteps by surface
('step_default','mech_footfall_2s'),('step_concrete','soil_concrete_2s'),('step_dirt','soil_dirt_2s'),('step_grass','soil_grass_2s'),
('step_mud','soil_mud_2s'),('step_water','soil_water_2s'),('step_deepwater','soil_in_water_2s'),('step_snow','soil_snow_2s'),('step_metal','soil_metal_2s'),
# mech body
('engine_up','mech_engine_powerup2'),('engine_down','mech_engine_powerdown'),('engine_water','mech_engine_water'),('crouch','mech_crouch'),('zoom','mech_zoom'),
('crunch','mech_crunch'),('landing','mech_landing'),('jumpjet','jumpjet'),('flush_coolant','mech_flush_coolant'),('falling','mech_falling'),('fall','mech_fall'),
('collide1','mech_collide'),('collide2','mech_collide1'),('collide3','mech_collide2'),('collide4','mech_collide3'),('collide5','mech_collide4'),
('nuke','mech_nuke'),('cockpit_crack','mech_cockpit_crack'),('crushed','mech_crushed'),('losslimb','mech_losslimb'),('limp','mech_limp'),
('eject_effect','eject_effect'),('radar','mech_radar'),
('warning_beep','mech_warning_beep'),('heat_warning','mech_heat_warning'),('heat_warning1','mech_heat_warning1'),
('missilelock','mech_missilelock'),('missilelockloop','mech_missilelockloop'),
# announcer
('vox_powerup','0001'),('vox_shutdown_init','0007'),('vox_shutdown_warning','0010'),('vox_shutdown','0009'),('vox_shutdown_off','0006'),
('vox_warning','0071'),('vox_heat_critical','0078'),('vox_destroyed','0079'),('vox_damaged','0017'),('vox_gyro_overload','0068'),('vox_gyro_ok','0069'),
('vox_coolant_depleted','0061'),('vox_ammo_explosion','0014'),('vox_ecm_engaged','0012'),('vox_ammo_jettison','0013'),('vox_masc_engaged','0045'),
('vox_tc_online','0047'),('vox_single_fire','0044'),('vox_group_fire','0048'),('vox_linked_fire','0049'),('vox_target_destroyed','0065'),
('vox_self_destruct','0046'),('vox_low_ammo','0063'),('vox_no_ammo','0011'),('vox_name_thor','targThor'),
('vox_equip_gyro','0017'),('vox_equip_engine','0018'),('vox_equip_sensor','0019'),('vox_equip_ams','0026'),('vox_equip_fcs','0034'),('vox_equip_bap','0035'),
('vox_equip_c3','0036'),('vox_equip_ecm','0037'),('vox_equip_sink','0038'),('vox_equip_tc','0039'),('vox_equip_jjets','0050'),('vox_equip_tag','0062'),('vox_equip_masc','0067'),
('vox_wep_pulselaser','0021'),('vox_wep_erlaser','0022'),('vox_wep_ppc','0023'),('vox_wep_erppc','0024'),('vox_wep_flamer','0025'),('vox_wep_gauss','0027'),
('vox_wep_ac','0028'),('vox_wep_mgun','0029'),('vox_wep_lrm','0030'),('vox_wep_srm','0031'),('vox_wep_narc','0032'),('vox_wep_streak','0033'),
# weapons
('wep_laser_large','wep_slaser_fire'),('wep_laser_medium','wep_slaser_medium_fire'),('wep_laser_small','wep_slaser_small_fire'),('wep_laser_on','wep_slaser_on'),
('wep_pulse','wep_pulse_fire'),('wep_erppc','wep_erppc_fire'),('wep_ppc_hit','wep_ppc_hit'),('wep_ppcfly','wep_ppcfly'),
('wep_laser_hit','wep_laser_hit'),('wep_erlaser_hit','wep_erlaser_hit'),('wep_pulselaser_hit','wep_pulselaser_hit'),
('wep_flame_beg','wep_flame_fire_beg'),('wep_flame_loop','wep_flame_fire_loop'),('wep_mgun','wep_mgun_fire'),('wep_mortar','wep_mortar_fire'),
('wep_gauss','wep_gauss_fire'),('wep_ac10','wep_ac10_fire'),('wep_uac10','wep_uac10_fire'),('wep_ac_hit','wep_ac_hit'),
('wep_ams_fire','wep_ams_fire'),('wep_ams_hit','wep_ams_hit'),
('wep_lrm5','wep_lrm05_fire'),('wep_lrm10','wep_lrm10_fire'),('wep_lrm15','wep_lrm15_fire'),('wep_lrm20','wep_lrm20_fire'),('wep_lrm_hit','wep_lrm_hit'),
('wep_srm2','wep_srm2_fire'),('wep_srm4','wep_srm4_fire'),('wep_srm6','wep_srm6_fire'),('wep_narc_hit','wep_narc_hit'),
('ammo_reload','ammo_reload'),('energy_recharge','energy_recharge'),('part_impact','part_impact'),
('exp_hit1','exp_hit1'),('exp_hit_big','exp_hit_big'),
]+[('ricochet%d'%i,'wep_ricochet%d'%i) for i in (1,2)]+[
# mech lab menu
('ui_rollover','sfx_button1'),('ui_select','sfx_button6'),('ui_icon_select','mechlab_select'),('ui_icon_rollover','mechlab_rollover'),('ui_error','mechlab_error'),('ui_move','mechlab_move')]
SR=22050; gap=np.zeros(int(0.15*SR),dtype=np.int16)
chunks=[gap]; pos=len(gap); table=[]
def load(n):
    raw=subprocess.run(['ffmpeg','-v','error','-i',S+n+'.wav','-ac','1','-ar',str(SR),'-f','s16le','-'],capture_output=True).stdout
    return np.frombuffer(raw,dtype=np.int16)
for k,f in clips:
    if not os.path.exists(S+f+'.wav'): print('MISSING',k,f); continue
    a=load(f); table.append((k,pos/SR,len(a)/SR)); chunks+=[a,gap]; pos+=len(a)+len(gap)
data=np.concatenate(chunks)
w=wave.open('/tmp/mw3/sfx/mw3_mech_sfx.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data.tobytes()); w.close()
lua="MechSoundSprite = {\n"+"\n".join('    %s = {%.3f, %.3f},'%(k,s,l) for k,s,l in table)+"\n}\n"
lua+="MechSoundOrder = {"+", ".join('"%s"'%k for k,_,_ in table)+"}\n"
open('/tmp/mw3/sfx/sprite.lua','w').write(lua)
print(len(table),'clips, %.1f s, %.1f MB'%(len(data)/SR,len(data)*2/1e6))
# loops
for out,f in (('mech_engine_loop','mech_engine_np2'),('mech_servo_loop','mech_servo')):
    a=load(f); w=wave.open('/tmp/mw3/sfx/%s.wav'%out,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(a.tobytes()); w.close()
