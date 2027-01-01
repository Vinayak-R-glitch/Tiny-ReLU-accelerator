typedef struct packed{
    logic [8:0] relu0,relu1;
    logic class_out;
} relu_out;
class monitor;
    virtual drv_dut_mon.mon dut_monif;
    mailbox #(relu_out) mon2scb;
    function new (input mailbox #(relu_out) mon2scb,virtual drv_dut_mon.mon dut_monif);
        this.dut_monif=dut_monif;
        this.