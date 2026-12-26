// Jane Street x Tiny Tapeout IHP 130nm CMOS5L Protocol Emulator ASIC
// 16-bit Programmable Pin-Banging Processor (64x16 Instruction RAM)
module tt_um_protocol_emu (
    input  wire [7:0] ui_in,    // [7]=prog_en, [6]=prog_sclk, [5]=prog_mosi, [4:0]=proto_in
    output wire [7:0] uo_out,   // Dedicated protocol outputs
    input  wire [7:0] uio_in,   // Bidirectional inputs
    output wire [7:0] uio_out,  // Bidirectional outputs
    output wire [7:0] uio_oe,   // Bidirectional direction (1=Output, 0=Input)
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    reg [15:0] imem [0:63];
    reg [5:0]  pc;
    reg [11:0] delay_cnt;
    reg [7:0]  out_reg;
    reg [7:0]  dir_reg;
    reg [15:0] shift_reg;
    reg [3:0]  bit_cnt;
    reg [5:0]  prog_addr;
    reg [3:0]  prog_bit;
    reg        prev_sclk;

    assign uo_out  = out_reg;
    assign uio_out = out_reg;
    assign uio_oe  = dir_reg;

    wire [15:0] instr = imem[pc];
    wire [3:0]  op    = instr[15:12];
    wire [11:0] imm   = instr[11:0];

    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 6'd0; delay_cnt <= 12'd0; out_reg <= 8'd0; dir_reg <= 8'hFF;
            shift_reg <= 16'd0; bit_cnt <= 4'd0; prog_addr <= 6'd0; prog_bit <= 4'd0; prev_sclk <= 1'b0;
            for (i = 0; i < 64; i = i + 1) imem[i] <= 16'h0000;
        end else if (ena) begin
            prev_sclk <= ui_in[6];
            if (ui_in[7]) begin
                // SPI Post-Fabrication Program Loader
                pc <= 6'd0; delay_cnt <= 12'd0;
                if (ui_in[6] && !prev_sclk) begin
                    shift_reg <= {shift_reg[14:0], ui_in[5]};
                    if (prog_bit == 4'd15) begin
                        imem[prog_addr] <= {shift_reg[14:0], ui_in[5]};
                        prog_addr <= prog_addr + 6'd1;
                        prog_bit  <= 4'd0;
                    end else prog_bit <= prog_bit + 4'd1;
                end
            end else begin
                prog_addr <= 6'd0; prog_bit <= 4'd0;
                if (delay_cnt != 12'd0) begin
                    delay_cnt <= delay_cnt - 12'd1;
                end else begin
                    case (op)
                        4'h0: pc <= pc + 6'd1;                      // NOP
                        4'h1: begin out_reg <= imm[7:0]; pc <= pc + 6'd1; end // SET_OUT
                        4'h2: begin dir_reg <= imm[7:0]; pc <= pc + 6'd1; end // SET_DIR
                        4'h3: begin delay_cnt <= imm; pc <= pc + 6'd1; end    // WAIT_CYC
                        4'h4: if (ui_in[imm[2:0]] == imm[3]) pc <= pc + 6'd1; // WAIT_PIN
                        4'h5: pc <= imm[5:0];                       // JMP
                        default: pc <= 6'd0;
                    endcase
                end
            end
        end
    end
endmodule
