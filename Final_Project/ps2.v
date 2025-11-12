module ps2(
    input clk,
    input rst,
    input ps2_clk,
    input ps2_data,
    output reg [8:0] data
    );

    reg [1:0] clk_state;
    // Synchronizer & falling-edge detector for ps2_clk
    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            clk_state <= 2'b00;
        end
        else begin
            clk_state <= {clk_state[0], ps2_clk};
        end
    end

    wire flag;
    assign flag = ~clk_state[0] & clk_state[1];
    // Internal state registers
    reg [3:0] state;
    reg [7:0] r_data;
    reg e_flag;
    reg f_flag;

    // Main FSM to receive and process data
    always @(posedge clk or negedge rst) begin 
        if(!rst) begin
            state <= 4'b0;
            r_data <= 8'b0;
            f_flag <= 1'b0;
            e_flag <= 1'b0;
            data <= 9'b0;
        end
        // On ps2_clk falling edge, receive one bit
        else if(flag) begin  
            if(state > 4'b1001) begin
                state <= 4'b0000; 
            end
            else begin
                if(state < 4'b1001 && state > 4'b0)
                    r_data[state-1] <= ps2_data;
                state <= state + 1'b1;
            end
        end
        // After a full frame is received, process the byte
        else if(state == 4'b1010 && |r_data) begin
            if(r_data == 8'b11110000) 
                f_flag <= 1'b1;
            else if(r_data == 8'b11100000)
                e_flag <= 1'b1;
            else
                if(f_flag) begin
                    f_flag <= 1'b0;
                    e_flag <= 1'b0;
                    data <= 9'b0;
                end
                else if(e_flag) begin
                    e_flag <= 1'b0;
                    data <= {1'b1, r_data};
                end
                else
                    data <= {1'b0, r_data};
            r_data <= 8'b00000000;
        end
    end
endmodule