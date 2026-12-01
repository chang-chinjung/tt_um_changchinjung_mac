`default_nettype none
// Tiny Tapeout GF180 1x1 Custom-GDS Blackbox Top Module Stub (Scheme B rev3 M1-M4 Only, §7.6)
// Physical implementation: gds/tt_um_changchinjung_mac.gds (SHA256: c489c57d1d99de4506954e2ea0b934b0bfcaabaf14217a99a4246c23fed6b164)
// Power interface: official Tiny Tapeout GF180 VDPWR / VGND (zero Metal5/Via4/FuseTop)
module tt_um_changchinjung_mac (
`ifdef GL_TEST
    inout  wire       VDPWR,
    inout  wire       VGND,
`endif
    input  wire [7:0] ui_in,    // [0]=SCK, [1]=MOSI, [2]=CS_n
    output wire [7:0] uo_out,   // [0]=MISO
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,      // 10 MHz REF_CLK
    input  wire       rst_n
);
endmodule
`default_nettype wire
