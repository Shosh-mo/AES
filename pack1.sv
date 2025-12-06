package pack1;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    //import shared_pkg::*;

    //sequence item class
    class my_sequence_item extends uvm_sequence_item;
        `uvm_object_utils(my_sequence_item)
        rand logic reset;
        rand logic [127 : 0] plain_text , cipher_key;
        rand logic valid_in;

        logic [127 : 0] cipher_text;
        logic valid_out;

        function new(string name = "my_sequence_item");
            super.new(name);
        endfunction

        //constraints
        
        constraint AES_const1 {
        reset dist {1:=90 , 0:=10};
        valid_in dist{1:=50, 0:=50};
        }
        
        constraint AES_const2{
            plain_text dist {128'hffffffffffffffffffffffffffffffff:/20 , [1 : 128'hfffffffffffffffffffffffffffffffe]:/60};
            cipher_key dist {128'hffffffffffffffffffffffffffffffff:/20 , [1 : 128'hfffffffffffffffffffffffffffffffe]:/60};
        }
        
        function void print();
            //$display("rst = %d , en = %d , data_in = %d , address = %d , data_out = %d , valid_out = %d",rst , en , data_in , address, data_out,valid_out);
        endfunction
    endclass

    //sequence class
    class my_sequence extends uvm_sequence #(my_sequence_item); //paAESetrized or not?
        `uvm_object_utils(my_sequence)
        my_sequence_item seq_item;
        function new(string name = "my_sequence");
            super.new(name);
        endfunction

        task pre_body;
            seq_item = my_sequence_item::type_id::create("seq_item"); //momkn da ytktb fe task l body 3ade
        endtask

        task body;
            int i;
        //reset
            start_item(seq_item);
            
            seq_item.reset = 0;
            seq_item.plain_text = 0;
            seq_item.cipher_key = 0; 
            seq_item.valid_in = 0;

            finish_item(seq_item);

            for(i=0;i<5;i=i+1) begin //perform 5 encryptions in a row
                start_item(seq_item);

                seq_item.randomize()with {valid_in==1;};

                finish_item(seq_item);
            end
            for(i=0;i<5;i=i+1) begin //perform 5 decryptions in a row
                start_item(seq_item);

                seq_item.randomize()with {valid_in==0;};

                finish_item(seq_item);
            end

            //encrypt the data 0
            start_item(seq_item);
            
            seq_item.reset = 1;
            seq_item.plain_text = 0;
            seq_item.cipher_key = $random; 
            seq_item.valid_in = 1;

            finish_item(seq_item);

            //encrypt using key 0
            start_item(seq_item);
            
            seq_item.reset = 1;
            seq_item.plain_text = $random;
            seq_item.cipher_key = 0; 
            seq_item.valid_in = 1;

            finish_item(seq_item);
        endtask
    endclass


    //sequence2 class
    class my_sequence2 extends uvm_sequence #(my_sequence_item); //paAESetrized or not?
        `uvm_object_utils(my_sequence2)
        my_sequence_item seq_item;
        function new(string name = "my_sequence2");
            super.new(name);
        endfunction

        task pre_body;
            seq_item = my_sequence_item::type_id::create("seq_item"); //momkn da ytktb fe task l body 3ade
        endtask

        task body;
        int i,fd;
        logic[127:0] plain_text_value;
            start_item(seq_item);
            //directed test sequence to test encryption and decryption
            seq_item.reset = 1;
            seq_item.plain_text = $random;
            seq_item.cipher_key = 128'hb6efad06b62dc4a41ade1e99e4b0e7ca; //key must be known
            seq_item.valid_in = 1;

            finish_item(seq_item);


            for(i=0;i<2;i=i+1) begin //2cycles to wait for the encrypted data
                start_item(seq_item);

                seq_item.randomize()with {reset==1;};; //make sure i don't reset

                finish_item(seq_item);
            end

            //test the decryption of the encrypted data
            start_item(seq_item);

            fd = $fopen("D:/Senior 2 ECE/verification/AES/AES-Verilog-main/output.txt","r");
            $fscanf(fd,"%h",plain_text_value);
            $fclose(fd);
            seq_item.reset = 1;
            seq_item.plain_text = plain_text_value;
            seq_item.cipher_key = 128'hb6efad06b62dc4a41ade1e99e4b0e7ca; 
            seq_item.valid_in = 0;

            finish_item(seq_item);

            for(i=0;i<2;i=i+1) begin //wait 2 cycles to perform encryption again
                start_item(seq_item);

                seq_item.randomize()with {reset==1;};; //make sure i don't reset

                finish_item(seq_item);
            end
            //test the encryption of the deccrypted data
            start_item(seq_item);

            fd = $fopen("D:/Senior 2 ECE/verification/AES/AES-Verilog-main/output2.txt","r");
            $fscanf(fd,"%h",plain_text_value);
            $fclose(fd);
            seq_item.reset = 1;
            seq_item.plain_text = plain_text_value;
            seq_item.cipher_key = 128'hb6efad06b62dc4a41ade1e99e4b0e7ca; 
            seq_item.valid_in = 1;

            finish_item(seq_item);
        endtask
    endclass

    //sequence3 class
    class my_sequence3 extends uvm_sequence #(my_sequence_item); //paAESetrized or not?
        `uvm_object_utils(my_sequence3)
        my_sequence_item seq_item;
        function new(string name = "my_sequence3");
            super.new(name);
        endfunction

        task pre_body;
            seq_item = my_sequence_item::type_id::create("seq_item"); //momkn da ytktb fe task l body 3ade
        endtask

        task body;
        int i;
        //random tests
            for(i=0;i<10;i=i+1) begin
                start_item(seq_item);

                seq_item.randomize();

                finish_item(seq_item);
            end
        endtask
    endclass

    //driver class
    class my_driver extends uvm_driver #(my_sequence_item);
        `uvm_component_utils(my_driver)
        virtual AES_if config_virtual_if;
        my_sequence_item seq_item_inst;
        function new(string name = "my_driver", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if(!uvm_config_db #(virtual AES_if)::get(this , "" , "AES_if_drv_mon" , config_virtual_if)) //tests if the "virtual interface" only is retrieved or not
                `uvm_fatal("build_phase" , "driver - unable to get the virtual interface");

            $display("inside my_driver build phase");
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            $display("inside my_driver connect phase");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            $display("inside my_driver run phase");
            forever begin
                seq_item_inst = my_sequence_item::type_id::create("seq_item_inst");

                seq_item_port.get_next_item(seq_item_inst);

                config_virtual_if.reset = seq_item_inst.reset; 
                config_virtual_if.plain_text = seq_item_inst.plain_text; 
                config_virtual_if.cipher_key = seq_item_inst.cipher_key; 
                config_virtual_if.valid_in = seq_item_inst.valid_in; 

                @(posedge config_virtual_if.clk);

                seq_item_port.item_done();

            end
        endtask
    endclass

    //monitor class
    class my_monitor extends uvm_monitor;
        `uvm_component_utils(my_monitor)
        virtual AES_if config_virtual_if;
        my_sequence_item my_sequence_item_inst;
        uvm_analysis_port #(my_sequence_item) my_analysis_port;

        function new(string name = "my_monitor", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            my_analysis_port = new("my_analysis_port",this);
            $display("inside my_monitor build phase");

            if(!uvm_config_db #(virtual AES_if)::get(this , "" , "AES_if_drv_mon" , config_virtual_if)) //tests if the "virtual interface" only is retrieved or not
                `uvm_fatal("build_phase" , "monitor - unable to get the virtual interface");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            $display("inside my_monitor run phase");

            forever begin
                @(posedge config_virtual_if.clk);

                my_sequence_item_inst = my_sequence_item::type_id::create("my_sequence_item_inst", this);

                // Sample DUT output
                my_sequence_item_inst.cipher_text = config_virtual_if.cipher_text;
                my_sequence_item_inst.valid_out = config_virtual_if.valid_out;

                // Also capture input values
                my_sequence_item_inst.reset = config_virtual_if.reset;
                my_sequence_item_inst.plain_text = config_virtual_if.plain_text;
                my_sequence_item_inst.cipher_key = config_virtual_if.cipher_key;
                my_sequence_item_inst.valid_in = config_virtual_if.valid_in;

                // Send to scoreboard and subscriber
                my_analysis_port.write(my_sequence_item_inst);
            end
        endtask
    endclass

    //sequencer class
    class my_sequencer extends uvm_sequencer #(my_sequence_item);
        `uvm_component_utils(my_sequencer)

        function new(string name = "my_sequencer", uvm_component parent = null);
            super.new(name,parent);
        endfunction
    endclass

    //agent class
    class my_agent extends uvm_agent;
        `uvm_component_utils(my_agent)
        uvm_analysis_port #(my_sequence_item) agent_port;

        my_sequencer my_sequencer_inst;
        my_driver my_driver_inst;
        my_monitor my_monitor_inst;
        virtual AES_if config_virtual_if;

        function new(string name = "my_agent", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agent_port = new("agent_port",this);
            my_sequencer_inst = my_sequencer::type_id::create("my_sequencer_inst",this);
            my_driver_inst = my_driver::type_id::create("my_driver_inst",this);
            my_monitor_inst = my_monitor::type_id::create("my_monitor_inst",this);

            if(!uvm_config_db #(virtual AES_if)::get(this , "" , "AES_if_agent" , config_virtual_if)) //tests if the "virtual interface" only is retrieved or not
                `uvm_fatal("build_phase" , "agent - unable to get the virtual interface");
            
            uvm_config_db #(virtual AES_if)::set(this,"*","AES_if_drv_mon",config_virtual_if); //the driver and monitor should get it
            
            $display("inside my_agent build phase");
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            my_monitor_inst.my_analysis_port.connect(agent_port);
            my_driver_inst.seq_item_port.connect(my_sequencer_inst.seq_item_export);
            $display("inside my_agent connect phase");
        endfunction
    endclass

    //scoreboard class
    class my_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(my_scoreboard)
        my_sequence_item my_sequence_item_inst2;
        uvm_analysis_imp #(my_sequence_item,my_scoreboard) my_analysis_imp;

        logic [127 : 0] exp_out;
        logic valid_out_ref;

        int error_count , correct_count;

        function new(string name = "my_scoreboard", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            my_analysis_imp = new("my_analysis_imp",this);
            $display("inside my_scoreboard build phase");
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            $display("inside my_scoreboard connect phase");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            $display("inside my_scoreboard run phase");
        endtask

        function void write(my_sequence_item t);
            static logic [127:0] exp_out_delayed,exp_out_delayed2,exp_out_delayed3,exp_out_enc,exp_out_dec;
            int fd,fd2;

            if (t == null) begin   
                `uvm_error("SCOREBOARD", "Received null transaction")
                return;
            end

            // Open file "key.txt" for writing
            fd = $fopen("D:/Senior 2 ECE/verification/AES/AES-Verilog-main/key.txt", "w");
            // Writing to file : First line writing the data , Second line writing the key
            $fdisplay(fd,"%h \n%h",t.plain_text , t.cipher_key);
            // Close the "key.txt"
            $fclose(fd);

            // "$system" task to run the python code and interact with SCOREBOARD through I/O files
            $system($sformatf("python \"D:/Senior 2 ECE/verification/AES/AES-Verilog-main/code_py.py\"")); //for encryption

            $system($sformatf("python \"D:/Senior 2 ECE/verification/AES/AES-Verilog-main/code_py2.py\""));//for decryption

            // Open file "output.txt" &"output2.txt" for reading
            fd = $fopen("D:/Senior 2 ECE/verification/AES/AES-Verilog-main/output.txt","r");
            fd2 = $fopen("D:/Senior 2 ECE/verification/AES/AES-Verilog-main/output2.txt","r");

            // Reading the output of python code through "output.txt" file
            $fscanf(fd,"%h",exp_out_enc);
            $fscanf(fd2,"%h",exp_out_dec);

            // Close the "output.txt"
            $fclose(fd);
            $fclose(fd2);

            if(!t.reset) begin
                exp_out_delayed = 0;
                exp_out_delayed2 = 0;
                exp_out = 128'h140f0f1011b5223d79587717ffd9ec3a; //decryption of zeros

                if(t.cipher_text === exp_out_delayed)begin
                correct_count++;
                end
                else begin
                    $display("FAILURE , OUT IS %h and EXP OUT IS %h ", t.cipher_text , exp_out_delayed);  
                    error_count++;
                    $display("at time ", $time);
                    $display("");
                end
            end

            else begin
                if(exp_out_delayed == t.cipher_text)begin
                    correct_count++;
                end
                else begin
                    $display("FAILURE , OUT IS %h and EXP OUT IS %h ", t.cipher_text , exp_out_delayed);  
                    $display("at time ", $time);
                    $display("");
                    error_count++;
                end
            exp_out = (t.valid_in)?exp_out_enc:exp_out_dec;
            end

            exp_out_delayed = exp_out_delayed2;
            exp_out_delayed2 = exp_out;
        endfunction

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            $display("number of correct is %0d" , correct_count);
            $display("number of errors is %0d" , error_count);
        endfunction
    endclass

    //subscriber class
    class my_subscriber extends uvm_subscriber #(my_sequence_item);
        `uvm_component_utils(my_subscriber);
        uvm_analysis_imp #(my_sequence_item,my_subscriber) my_analysis_imp2;
        my_sequence_item my_sequence_item_inst;

        logic reset;
        logic [127 : 0] plain_text , cipher_key;
        logic valid_in;
        logic [127 : 0] cipher_text;
        logic valid_out;


        covergroup cov_grp;
            rst_cp: coverpoint reset;
            valid_in_cp: coverpoint valid_in;
            plain_text_cp: coverpoint plain_text{
                bins max_i = {128'hffffffffffffffffffffffffffffffff};
                bins min_i = {0};
                bins others_i = {[1 : 128'hfffffffffffffffffffffffffffffffe]};
            }
            cipher_key_cp: coverpoint cipher_key{
                bins max_i = {128'hffffffffffffffffffffffffffffffff};
                bins min_i = {0};
                bins others_i = {[1 : 128'hfffffffffffffffffffffffffffffffe]};
            }
            cross plain_text_cp , valid_in_cp;
            cross cipher_key_cp , valid_in_cp;

        endgroup

        function new(string name = "my_subscriber", uvm_component parent = null);
            super.new(name,parent);
            cov_grp = new();

        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            my_analysis_imp2 = new("my_analysis_imp2",this);
            $display("inside my_subscriber build phase");
        endfunction

        function void write (my_sequence_item t); //to override all virtual methods of abstract superclass 'uvm_subscriber'
            reset = t.reset;
            plain_text = t.plain_text;
            cipher_key = t.cipher_key;
            valid_in = t.valid_in;
            cipher_text = t.cipher_text;
            valid_out = t.valid_out;
            cov_grp.sample();
        endfunction
    endclass

    //env class
    class my_env extends uvm_env;
        `uvm_component_utils(my_env)

        my_agent my_agent_inst;
        my_scoreboard my_scoreboard_inst;
        my_subscriber my_subscriber_inst;
        virtual AES_if config_virtual_if;

        function new(string name = "my_env", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            my_agent_inst = my_agent::type_id::create("my_agent_inst",this);
            my_scoreboard_inst = my_scoreboard::type_id::create("my_scoreboard_inst",this);
            my_subscriber_inst = my_subscriber::type_id::create("my_subscriber_inst",this);

            if(!uvm_config_db #(virtual AES_if)::get(this , "" , "AES_if_env" , config_virtual_if)) //tests if the "virtual interface" only is retrieved or not
                `uvm_fatal("build_phase" , "env - unable to get the virtual interface");
            
            uvm_config_db #(virtual AES_if)::set(this,"my_agent_inst","AES_if_agent",config_virtual_if);

            $display("inside my_env build phase");
        endfunction

        function void connect_phase(uvm_phase phase);
            my_agent_inst.agent_port.connect(my_scoreboard_inst.my_analysis_imp);
            my_agent_inst.agent_port.connect(my_subscriber_inst.my_analysis_imp2);
        endfunction
    endclass

    //test class
    class my_test extends uvm_test;
        `uvm_component_utils(my_test)

        my_env my_env_inst;
        my_sequence my_sequence_inst;
        my_sequence2 my_sequence_inst2;
        my_sequence3 my_sequence_inst3;
        virtual AES_if config_virtual_if;

        function new(string name = "my_test", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            my_env_inst = my_env::type_id::create("my_env_inst",this);
            my_sequence_inst = my_sequence::type_id::create("my_sequence_inst");
            my_sequence_inst2 = my_sequence2::type_id::create("my_sequence_inst2");
            my_sequence_inst3 = my_sequence3::type_id::create("my_sequence_inst3");


            if(!uvm_config_db #(virtual AES_if)::get(this , "" , "AES_IF" , config_virtual_if)) //tests if the "virtual interface" only is retrieved or not
                `uvm_fatal("build_phase" , "Test - unable to get the virtual interface");
            
            uvm_config_db #(virtual AES_if)::set(this,"my_env_inst","AES_if_env",config_virtual_if);

            $display("inside my_test build phase");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            $display("inside my_test run phase");
            my_sequence_inst.start(my_env_inst.my_agent_inst.my_sequencer_inst);
            my_sequence_inst2.start(my_env_inst.my_agent_inst.my_sequencer_inst);
            my_sequence_inst3.start(my_env_inst.my_agent_inst.my_sequencer_inst);

            phase.drop_objection(this);
        endtask
    endclass
endpackage