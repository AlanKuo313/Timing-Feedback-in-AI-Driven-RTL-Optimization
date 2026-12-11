module issue_select #(
    parameter NUM_ENTRIES = 32,
    parameter TAG_WIDTH   = 8,
    parameter DATA_WIDTH  = 32,
    parameter OPCODE_WIDTH = 8,
    parameter NUM_FU      = 4,

    localparam INDEX_WIDTH =
        (NUM_ENTRIES > 1) ? $clog2(NUM_ENTRIES) : 1,

    localparam FU_WIDTH =
        (NUM_FU > 1) ? $clog2(NUM_FU) : 1
)(
    input logic clk,

    // Instruction entry status
    input logic [NUM_ENTRIES-1:0] entry_valid,
    input logic [NUM_ENTRIES-1:0] src1_ready,
    input logic [NUM_ENTRIES-1:0] src2_ready,

    // Source and destination register tags
    input logic [NUM_ENTRIES*TAG_WIDTH-1:0] src1_tags,
    input logic [NUM_ENTRIES*TAG_WIDTH-1:0] src2_tags,
    input logic [NUM_ENTRIES*TAG_WIDTH-1:0] dst_tags,

    // Instruction operand data
    input logic [NUM_ENTRIES*DATA_WIDTH-1:0] src1_data,
    input logic [NUM_ENTRIES*DATA_WIDTH-1:0] src2_data,

    // Instruction information
    input logic [NUM_ENTRIES*OPCODE_WIDTH-1:0] opcodes,
    input logic [NUM_ENTRIES*FU_WIDTH-1:0] fu_types,

    // Functional unit availability
    input logic [NUM_FU-1:0] fu_available,

    // Wakeup broadcast bus 0
    input logic wakeup0_valid,
    input logic [TAG_WIDTH-1:0] wakeup0_tag,
    input logic [DATA_WIDTH-1:0] wakeup0_data,

    // Wakeup broadcast bus 1
    input logic wakeup1_valid,
    input logic [TAG_WIDTH-1:0] wakeup1_tag,
    input logic [DATA_WIDTH-1:0] wakeup1_data,

    // Registered issue outputs
    output logic issue_valid,
    output logic [INDEX_WIDTH-1:0] issue_index,
    output logic [TAG_WIDTH-1:0] issue_dst_tag,
    output logic [DATA_WIDTH-1:0] issue_src1,
    output logic [DATA_WIDTH-1:0] issue_src2,
    output logic [OPCODE_WIDTH-1:0] issue_opcode,
    output logic [FU_WIDTH-1:0] issue_fu
);

    logic [NUM_ENTRIES-1:0] src1_match0;
    logic [NUM_ENTRIES-1:0] src1_match1;

    logic [NUM_ENTRIES-1:0] src2_match0;
    logic [NUM_ENTRIES-1:0] src2_match1;

    logic [NUM_ENTRIES-1:0] src1_effective_ready;
    logic [NUM_ENTRIES-1:0] src2_effective_ready;

    logic [NUM_ENTRIES-1:0] eligible;

    logic issue_valid_comb;
    logic [INDEX_WIDTH-1:0] issue_index_comb;
    logic [TAG_WIDTH-1:0] issue_dst_tag_comb;
    logic [DATA_WIDTH-1:0] issue_src1_comb;
    logic [DATA_WIDTH-1:0] issue_src2_comb;
    logic [OPCODE_WIDTH-1:0] issue_opcode_comb;
    logic [FU_WIDTH-1:0] issue_fu_comb;

    // -------------------------------------------------
    // Stage 1: Wakeup and eligibility checking
    // -------------------------------------------------

    generate
        for (genvar i = 0; i < NUM_ENTRIES; i++) begin : entries

            wire [TAG_WIDTH-1:0] tag1;
            wire [TAG_WIDTH-1:0] tag2;
            wire [FU_WIDTH-1:0] fu_type;

            assign tag1 =
                src1_tags[i*TAG_WIDTH +: TAG_WIDTH];

            assign tag2 =
                src2_tags[i*TAG_WIDTH +: TAG_WIDTH];

            assign fu_type =
                fu_types[i*FU_WIDTH +: FU_WIDTH];

            // Source operand 1 wakeup
            assign src1_match0[i] =
                wakeup0_valid && (tag1 == wakeup0_tag);

            assign src1_match1[i] =
                wakeup1_valid && (tag1 == wakeup1_tag);

            // Source operand 2 wakeup
            assign src2_match0[i] =
                wakeup0_valid && (tag2 == wakeup0_tag);

            assign src2_match1[i] =
                wakeup1_valid && (tag2 == wakeup1_tag);

            // Effective readiness
            assign src1_effective_ready[i] =
                src1_ready[i] ||
                src1_match0[i] ||
                src1_match1[i];

            assign src2_effective_ready[i] =
                src2_ready[i] ||
                src2_match0[i] ||
                src2_match1[i];

            // Instruction eligibility
            assign eligible[i] =
                entry_valid[i] &&
                src1_effective_ready[i] &&
                src2_effective_ready[i] &&
                (int'(fu_type) < NUM_FU) &&
                fu_available[fu_type];

        end
    endgenerate

    // -------------------------------------------------
    // Stage 2: Priority selection and payload selection
    // Highest-index eligible entry wins.
    // -------------------------------------------------

    always_comb begin

        issue_valid_comb   = 1'b0;
        issue_index_comb   = '0;
        issue_dst_tag_comb = '0;
        issue_src1_comb    = '0;
        issue_src2_comb    = '0;
        issue_opcode_comb  = '0;
        issue_fu_comb      = '0;

        for (int i = 0; i < NUM_ENTRIES; i++) begin

            if (eligible[i]) begin

                issue_valid_comb = 1'b1;

                issue_index_comb = INDEX_WIDTH'(i);

                issue_dst_tag_comb =
                    dst_tags[i*TAG_WIDTH +: TAG_WIDTH];

                issue_opcode_comb =
                    opcodes[i*OPCODE_WIDTH +: OPCODE_WIDTH];

                issue_fu_comb =
                    fu_types[i*FU_WIDTH +: FU_WIDTH];

                // Source operand 1 forwarding
                if (src1_ready[i])
                    issue_src1_comb =
                        src1_data[i*DATA_WIDTH +: DATA_WIDTH];

                else if (src1_match1[i])
                    issue_src1_comb = wakeup1_data;

                else
                    issue_src1_comb = wakeup0_data;

                // Source operand 2 forwarding
                if (src2_ready[i])
                    issue_src2_comb =
                        src2_data[i*DATA_WIDTH +: DATA_WIDTH];

                else if (src2_match1[i])
                    issue_src2_comb = wakeup1_data;

                else
                    issue_src2_comb = wakeup0_data;

            end
        end
    end

    // -------------------------------------------------
    // Stage 3: Registered outputs
    // -------------------------------------------------

    always_ff @(posedge clk) begin

        issue_valid   <= issue_valid_comb;
        issue_index   <= issue_index_comb;
        issue_dst_tag <= issue_dst_tag_comb;
        issue_src1    <= issue_src1_comb;
        issue_src2    <= issue_src2_comb;
        issue_opcode  <= issue_opcode_comb;
        issue_fu      <= issue_fu_comb;

    end

endmodule
