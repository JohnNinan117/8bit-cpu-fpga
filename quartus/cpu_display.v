module cpu_display(

    input [5:0] char_column,
    input [3:0] char_row,

    input [4:0] pc_out,
    input [15:0] last_instruction,

    input [7:0] r0_out,
    input [7:0] r1_out,
    input [7:0] r2_out,
    input [7:0] r3_out,

    input [7:0] output_value,

    input zero_flag,
    input halted,
    input auto_mode,
    input program_select,

    output reg [6:0] char_code

);


// Convert a 4-bit hexadecimal value to an ASCII character

function [6:0] hex_to_ascii;
	input [3:0] value;
	
	begin
		if(value < 4'd10)
			hex_to_ascii = 7'd48 + value;
		else
			hex_to_ascii = 7'd65 + (value - 4'd10);
	end

endfunction


// Each display line contains up to 36 ASCII characters
reg [0:287] line;
reg [7:0] register_value;

wire [3:0] instruction_opcode;

assign instruction_opcode = last_instruction[15:12];

always @(*) begin

    // Default to a blank line
    line = {36{8'h20}};
    register_value = 8'd0;

    case (char_row)

        // Dashboard title
        4'd1: begin
            line[0 +: 136] = "8-bit CPU Monitor";
        end

        // Horizontal separators
        4'd2, 4'd7: begin
            line = {36{8'h2D}};
        end

        // Selected program
        4'd3: begin
            line[0 +: 72] = "Program: ";

            if (program_select)
                line[72 +: 80] = "Countdown ";
            else
                line[72 +: 80] = "Arithmetic";
        end

        // Execution mode
        4'd4: begin
            line[0 +: 72] = "Mode:    ";

            if (auto_mode)
                line[72 +: 72] = "Automatic";
            else
                line[72 +: 72] = "Manual   ";
        end

        // Program counter
        4'd5: begin
            line[0 +: 88] = "Next PC: 0x";
            line[88 +: 8] = hex_to_ascii({3'b000, pc_out[4]});
            line[96 +: 8] = hex_to_ascii(pc_out[3:0]);
        end

        // Last completed instruction
        4'd6: begin
            line[0 +: 72] = "Last:    ";

            case (instruction_opcode)
                4'h0: line[72 +: 32] = "None";
                4'h1: line[72 +: 32] = "LDI ";
                4'h2: line[72 +: 32] = "ADD ";
                4'h3: line[72 +: 32] = "SUB ";
                4'h4: line[72 +: 32] = "AND ";
                4'h5: line[72 +: 32] = "OR  ";
                4'h6: line[72 +: 32] = "JNZ ";
                4'h7: line[72 +: 32] = "OUT ";
                4'h8: line[72 +: 32] = "HALT";
                default: line[72 +: 32] = "????";
            endcase

            // Destination register
            if (instruction_opcode >= 4'h1 &&
                instruction_opcode <= 4'h7) begin

                line[104 +: 8] = "R";
                line[112 +: 8] =
                    hex_to_ascii({2'b00, last_instruction[11:10]});

            end

            // Source register for ALU instructions
            if (instruction_opcode >= 4'h2 &&
                instruction_opcode <= 4'h5) begin

                line[120 +: 32] = ", R ";
                line[144 +: 8] =
                    hex_to_ascii({2'b00, last_instruction[9:8]});

            end

            // Immediate value for LDI
            if (instruction_opcode == 4'h1) begin
                line[120 +: 32] = ", 0x";
                line[152 +: 8] =
                    hex_to_ascii(last_instruction[7:4]);
                line[160 +: 8] =
                    hex_to_ascii(last_instruction[3:0]);
            end

            // Branch destination for JNZ
            if (instruction_opcode == 4'h6) begin
                line[120 +: 32] = ", 0x";
                line[152 +: 8] =
                    hex_to_ascii({3'b000, last_instruction[4]});
                line[160 +: 8] =
                    hex_to_ascii(last_instruction[3:0]);
            end
        end

        // Section headings
        4'd8: begin
            line[0 +: 72] = "Registers";
            line[160 +: 48] = "Output";
        end

        // R0 and CPU output
        4'd9: begin
            register_value = r0_out;

            line[160 +: 16] = "0x";
            line[176 +: 8] = hex_to_ascii(output_value[7:4]);
            line[184 +: 8] = hex_to_ascii(output_value[3:0]);
        end

        // R1
        4'd10: begin
            register_value = r1_out;
        end

        // R2 and zero flag
        4'd11: begin
            register_value = r2_out;

            line[160 +: 48] = "Zero: ";
            line[208 +: 8] = zero_flag ? "1" : "0";
        end

        // R3 and halt flag
        4'd12: begin
            register_value = r3_out;

            line[160 +: 48] = "Halt: ";
            line[208 +: 8] = halted ? "1" : "0";
        end

        // CPU execution status
        4'd14: begin
            line[0 +: 64] = "Status: ";

            if (halted)
                line[64 +: 56] = "Halted ";
            else if (auto_mode)
                line[64 +: 56] = "Running";
            else
                line[64 +: 56] = "Ready  ";
        end

        default: ;

    endcase

    // Common formatting for registers R0 through R3
    if (char_row >= 4'd9 && char_row <= 4'd12) begin

        line[0 +: 8] = "R";
        line[8 +: 8] = hex_to_ascii(char_row - 4'd9);
        line[16 +: 32] = ": 0x";

        line[48 +: 8] = hex_to_ascii(register_value[7:4]);
        line[56 +: 8] = hex_to_ascii(register_value[3:0]);

    end

    // Select the ASCII character at the current screen position
    // Leave a two-character margin on either side
    char_code = " ";

    if (char_column >= 6'd2 && char_column < 6'd38)
        char_code = line[(char_column - 6'd2) * 8 +: 8];

end


endmodule