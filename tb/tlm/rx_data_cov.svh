covergroup uart_tlm_cov_grp @(sample_e);
  // Merge packet coverage
  type_option.merge_instances = 1;

  rx_data_cov: coverpoint rx_data {
    bins all_zero       = {8'h00};
    bins all_one        = {8'hff};
    bins alternating_55 = {8'h55};
    bins alternating_aa = {8'haa};
    bins lsb_only       = {8'h01};
    bins msb_only       = {8'h80};
    bins msb_clear      = {8'h7f};
    bins lsb_clear      = {8'hfe};
    bins low_nibble     = {8'h0f};
    bins high_nibble    = {8'hf0};
  }
endgroup
