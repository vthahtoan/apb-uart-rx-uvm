covergroup uart_tlm_cov_grp @(sample_e);
  // Merge packet coverage
  type_option.merge_instances = 1;

  rx_data_cov: coverpoint rx_data {
    bins rx_data_pat1 = {8'h00};
    bins rx_data_pat2 = {8'hff};
    bins rx_data_pat3 = {8'h55};
    bins rx_data_pat4 = {8'haa};
    bins rx_data_others[] = default;
  }
endgroup
