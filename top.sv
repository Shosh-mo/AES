module top();
    import uvm_pkg::*;
    import pack1::*;
    `include "uvm_macros.svh"

    bit clk;
    AES_if vif(clk);
    wrapper DUT (vif);

    initial begin
        forever begin
            #1 clk = ~clk;
        end
    end
    
    initial begin
        uvm_config_db#(virtual AES_if)::set(null , "uvm_test_top" , "AES_IF" , vif);
        run_test("my_test");
    end
endmodule