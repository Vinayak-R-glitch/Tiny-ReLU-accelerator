interface drv_dut_mon(input bit clk);
    logic [3:0] in1,in2,in3;
    logic [2:0] w00,w01,w02,w10,w11,w12;
    logic [8:0] relu0,relu1; logic class_out;
    clocking cb_drv(@posedge clk);
        output in1,in2,in3,w00,w01,w02,w10,w11,w12;;
    endclocking
    clocking cb_mon(@posedge clk);
        input relu0,relu1,class_out;
    endclocking
    modport drv(clocking cb_drv);
    modport dut(input in1,in2,in3,w00,w01,w02,w10,w11,w12,clk;
    output relu0,relu1,class_out
    );
    modport mon(clocking cb_mon);
endinterface
class Driver;
    mailbox #(transaction) gen2drv;
    virtual drv_dut_mon.drv drv_dutif;
    function new (input mailbox #(transaction) gen2drv, virtual drv_dut.drv drv_dutif);
        this.gen2drv=gen2drv;
        this.drv_dutif=drv_dutif;
    endfunction
    task run();
        transaction tr;
        forever begin
            gen2drv.get(tr);
            @drv_dutif.cb;
            drv_dutif.cb.in1<=tr.in1; drv_dutif.cb.in2<=tr.in2; drv_dutif.cb.in3<=tr.in3;
            drv_dutif.cb.w00<=tr.w00; drv_dutif.cb.w01<=tr.w01; drv_dutif.cb.w02<=tr.w02;
            drv_dutif.cb.w10<=tr.w10; drv_dutif.cb.w11<=tr.w11; drv_dutif.cb.w12<=tr.w12;
        end
    endtask
endclass