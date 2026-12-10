module control_multiplier(
    input wire clk,
    input wire reset,
    input wire start,
    output reg loadM,
    output reg loadQ,
    output reg load_stage1,
    output reg load_stage2,
    output reg loadP,
    output reg rstM,
    output reg rstQ,
    output reg rstP,
    output reg busy,
    output reg done
);

    localparam IDLE = 3'b000;
    localparam COMPUTE1 = 3'b001;
    localparam COMPUTE2 = 3'b010;
    localparam COMPUTE3 = 3'b011;
    localparam DONE = 3'b100;
    reg [2:0] state, next_state;
    always @(*) begin
        loadM = 1'b0;
        loadQ = 1'b0;
        load_stage1 = 1'b0;
        load_stage2 = 1'b0;
        loadP = 1'b0;
        rstM = 1'b0;
        rstQ = 1'b0;
        rstP = 1'b0;
        done = 1'b0;
        busy = 1'b0; 
        next_state = IDLE;
        case(state)
            IDLE: begin
                if (start) begin
                    next_state = COMPUTE1;
                    loadM = 1'b1;
                    loadQ = 1'b1;
                    busy = 1'b1;
                end else begin
                    next_state = IDLE;
                    rstM = 1'b1;
                    rstQ = 1'b1;
                    rstP = 1'b1;
                    busy = 1'b0;
                end
            end
            COMPUTE1: begin
                next_state = COMPUTE2;
                load_stage1 = 1'b1;
                busy = 1'b1;
            end
            COMPUTE2: begin
                next_state = COMPUTE3;
                load_stage2 = 1'b1;
                busy = 1'b1;
            end
            COMPUTE3: begin
                next_state = DONE;
                loadP = 1'b1;
                busy = 1'b1;
            end
            DONE: begin
                next_state = DONE; 
                done = 1'b1;
                busy = 1'b0;
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end
endmodule
