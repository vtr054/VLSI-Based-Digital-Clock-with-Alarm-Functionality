# =============================================================================
# Constraints File: basys3_clock.xdc
# Board: Digilent Basys 3 (Artix-7 XC7A35TCPG236-1)
# Description: Physical pin mapping for the digital clock inputs and outputs.
# =============================================================================

# -----------------------------------------------------------------------------
# System Clock (100 MHz Onboard Oscillator)
# -----------------------------------------------------------------------------
set_property PACKAGE_PIN W5 [get_ports clk]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# -----------------------------------------------------------------------------
# Asynchronous Reset (Slide Switch SW0)
# -----------------------------------------------------------------------------
set_property PACKAGE_PIN V17 [get_ports rst]						
	set_property IOSTANDARD LVCMOS33 [get_ports rst]

# -----------------------------------------------------------------------------
# Control Switches
# -----------------------------------------------------------------------------
# alarm_en (Slide Switch SW1)
set_property PACKAGE_PIN V16 [get_ports alarm_en]					
	set_property IOSTANDARD LVCMOS33 [get_ports alarm_en]

# disp_mode (Slide Switch SW2)
set_property PACKAGE_PIN W16 [get_ports disp_mode]					
	set_property IOSTANDARD LVCMOS33 [get_ports disp_mode]

# set_time_mode (Slide Switch SW3)
set_property PACKAGE_PIN W17 [get_ports set_time_mode]				
	set_property IOSTANDARD LVCMOS33 [get_ports set_time_mode]

# set_alarm_mode (Slide Switch SW4)
set_property PACKAGE_PIN W15 [get_ports set_alarm_mode]				
	set_property IOSTANDARD LVCMOS33 [get_ports set_alarm_mode]

# -----------------------------------------------------------------------------
# Interactive Push Buttons
# -----------------------------------------------------------------------------
# btn_hour_inc (BTNU - Up Button)
set_property PACKAGE_PIN T18 [get_ports btn_hour_inc]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_hour_inc]

# btn_min_inc (BTNL - Left Button)
set_property PACKAGE_PIN W19 [get_ports btn_min_inc]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_min_inc]

# btn_snooze (BTNC - Center Button)
set_property PACKAGE_PIN U18 [get_ports btn_snooze]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_snooze]

# -----------------------------------------------------------------------------
# Seven-Segment Display Cathodes (Active-Low)
# -----------------------------------------------------------------------------
# seg[0] -> segment a
set_property PACKAGE_PIN W7 [get_ports {seg[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]
# seg[1] -> segment b
set_property PACKAGE_PIN W6 [get_ports {seg[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
# seg[2] -> segment c
set_property PACKAGE_PIN U8 [get_ports {seg[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
# seg[3] -> segment d
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
# seg[4] -> segment e
set_property PACKAGE_PIN U5 [get_ports {seg[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
# seg[5] -> segment f
set_property PACKAGE_PIN V5 [get_ports {seg[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
# seg[6] -> segment g
set_property PACKAGE_PIN U7 [get_ports {seg[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]

# Decimal Point (Active-Low)
set_property PACKAGE_PIN V7 [get_ports dp]							
	set_property IOSTANDARD LVCMOS33 [get_ports dp]

# -----------------------------------------------------------------------------
# Seven-Segment Display Anodes (Active-Low Digit Enable)
# -----------------------------------------------------------------------------
# anode[0] -> Digit 0 (Rightmost)
set_property PACKAGE_PIN U2 [get_ports {anode[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode[0]}]
# anode[1] -> Digit 1
set_property PACKAGE_PIN U4 [get_ports {anode[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode[1]}]
# anode[2] -> Digit 2
set_property PACKAGE_PIN V4 [get_ports {anode[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode[2]}]
# anode[3] -> Digit 3 (Leftmost)
set_property PACKAGE_PIN W4 [get_ports {anode[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode[3]}]

# -----------------------------------------------------------------------------
# Outputs (LEDs & Buzzer)
# -----------------------------------------------------------------------------
# alarm_led (LED LD0)
set_property PACKAGE_PIN U16 [get_ports alarm_led]					
	set_property IOSTANDARD LVCMOS33 [get_ports alarm_led]

# alarm_buzzer (PMOD JB Pin 1 - can connect to external buzzer)
set_property PACKAGE_PIN A14 [get_ports alarm_buzzer]					
	set_property IOSTANDARD LVCMOS33 [get_ports alarm_buzzer]

# -----------------------------------------------------------------------------
# Configuration Constraints (Standard for Artix-7 boards)
# -----------------------------------------------------------------------------
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
