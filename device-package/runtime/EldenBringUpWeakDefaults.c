/* AUTO-GENERATED bring-up defaults for symbols whose provider component is not built. */
/* Hidden weak: a real definition in any linked object wins. Functions return -1, */
/* variables are zero-filled storage. All providers are boot-arg-gated optional features. */
#include <stdint.h>

/* BootDiagExport.c declares this as a pointer-to-array (not a function); the earlier
 * classification excluded it as a false-positive and it shares a name prefix with
 * native_adreno_tl_count in BootLogDefaults. GPU telemetry provider is optional. */
__attribute__((weak, visibility("hidden"))) volatile uint64_t (*native_adreno_tl)[8];

__attribute__((weak, visibility("hidden"))) int EldenWifiSmmu4KAuditDeclaredContext(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int EldenWifiSmmu4KBindTableMemory(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int EldenWifiSmmu4KBuild(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int EldenWifiSmmu4KProgramDisabledContext(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int EldenWifiSmmu4KSyncContextTlb(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int armcpu_gic_clear_pending(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int armcpu_psci_idle_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int armcpu_sleep_psci_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_appos_publish(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_appos_volume_authorized(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_appos_volume_device(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_buttons_inject_power_press(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_get_position(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_init_cci(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_power_off(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_power_on(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_set_deferred_cooldown(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_set_position(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_gt9764_tb322fc_config(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_haptics_hw_set_active(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_haptics_system_sleep(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_pwr_arbiter_acquire(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_pwr_arbiter_can_arm_sleep_tcs(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_pwr_arbiter_register_backend(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_pwr_arbiter_release(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_pwr_arbiter_snapshot(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wcn_bt_acquire(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wcn_bt_stop(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_dump_wake_pins(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_pm_command(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_probe(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_s2idle_arm_irq(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_s2idle_can_wake(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_s2idle_poll_pending(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int elden_wifi_system_sleep(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int ml_static_mfree_prepare(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_aks_per_user_not_found(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_gpu_role_thread(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_gpu_trace_snapshot(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_legacy_phase1_e1_snapshot(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_legacy_phase1_latch_snapshot(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int native_ufs_ah8_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int nw_awdl_diag_rxcfg(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int nw_wifi_diag_summary(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_battery_charge_limit_refresh(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_cpufreq_bright_save_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_cpufreq_lut_snapshot_copy(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_cpufreq_panel_off_park_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_cpufreq_snapshot_text(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_display_standby_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_display_standby_diag_row(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_fp_status_text(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_kb_backlight_apply(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_led_refresh(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_panel_power_control(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_panel_power_stats(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_power_policy_set_mode(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_touch_trace_freeze(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_wait_display_ready(void) { return -1; }
__attribute__((weak, visibility("hidden"))) int sheng_wifi_aspm_control(void) { return -1; }

__attribute__((weak, visibility("hidden"))) volatile uint64_t armcpu_sleep_deep[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t armcpu_sleep_psci_override[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t cs_native4k_chunk_ticks[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t cs_native4k_digest_bytes[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t cs_native4k_digest_cpu[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t cs_native4k_digest_wall[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t cs_native4k_record_ticks[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t elden_wifi_stats[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_adreno_bo_hook[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_adreno_tl_cap[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aes_bad_requests[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aes_key_queries[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aes_last_refused_query[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aes_last_unsupported_bits[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aes_refused_queries[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_last_overflow_sel[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_overflow_calls[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_ring[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_ring_seq[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_sel_count[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_sel_rc[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_user_calls[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_user_sel_count[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_aks_user_sel_rc[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_backlight_bl_en[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_cpufreq_count[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_cpufreq_ring[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_gpu_dcvs_extra[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_gpu_ifpc[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_gpu_llcc[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_legacy_panel_off[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_error[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_frames[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_report_count[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_report_ring[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_snapshot[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_snapshot_request[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_snapshot_seq[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_stage_done[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_touch_wake_diag[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_ufs_readv_enabled[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t native_wifi_aspm[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_charge_limit_pct[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_idle_disallowed[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_idle_enter[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_idle_sigp_cleared[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_idle_sigp_refused[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_kb_backlight_level[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_led_mode[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_pm_settings_mask[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_pmu_fixup[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_power_mode[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_power_policy_stats[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_sb_wait_hook[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_sb_wait_tid[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_system_sleeping[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_unnest_hook[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_user_exit_hook[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_user_fault_hook[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_wifi_sleep_off_enabled[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t sheng_wifi_sleep_stats[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_dt_miss_seq[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_dt_misses[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_calls[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_other_selectors[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_sel_calls[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_sel_failures[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_sel_last_failure[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t unixnu_uc_seq[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_error_stage[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_errors[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_frames_dropped[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_frames_in[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_frames_out[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_host_sessions[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_paravirt_messages[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_paravirt_opens[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_paravirt_refused[32];
__attribute__((weak, visibility("hidden"))) volatile uint64_t vt_paravirt_stage[32];
