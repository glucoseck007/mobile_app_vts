package vn.dktn.vts.entity;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class MonthlyStatistic {
    private String month;
    private long total;
    private long pending;
    private long accepted;
    private long rejected;
    private long completed;

//    private LocalDate startDate;
//    private LocalDate endDate;

}
