package com.ruoyi.device.mapper.provider;

import com.ruoyi.device.domain.PileIndoor;

import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.time.ZoneId;

public class PileIndoorSqlProvider {

    public String insertWithSubTable(Map<String, Object> params) {
        PileIndoor data = (PileIndoor) params.get("data");

        if (data.getCreateTime() == null) {
            data.setCreateTime(new Date());
        }

        LocalDateTime ldt = data.getCreateTime().toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime();
        String table = "pile_indoor_" + DateTimeFormatter.ofPattern("yyyyMM").format(ldt);

        return new StringBuilder()
                .append("INSERT INTO ").append(table)
                .append(" (pile_id, indoor_temp, indoor_humidity, co_level, record_time, create_by, create_time, remark) ")
                .append("VALUES (#{data.pileId}, #{data.indoorTemp}, #{data.indoorHumidity}, #{data.coLevel}, ")
                .append("#{data.recordTime}, #{data.createBy}, #{data.createTime}, #{data.remark})")
                .toString();
    }

    public String selectByTimeRangeWithSubTable(Map<String, Object> params) {
        LocalDateTime start = (LocalDateTime) params.get("start");
        LocalDateTime end = (LocalDateTime) params.get("end");

        List<String> tableList = getTableListBetweenWithSubTable(start, end);
        StringBuilder sb = new StringBuilder();
        for (String table : tableList) {
            sb.append("SELECT * FROM ").append(table)
                    .append(" WHERE record_time >= #{start} AND record_time < #{end} UNION ALL ");
        }
        sb.setLength(sb.length() - " UNION ALL ".length()); // 去掉最后的 UNION ALL
        return sb.toString();
    }

    private List<String> getTableListBetweenWithSubTable(LocalDateTime start, LocalDateTime end) {
        List<String> tables = new ArrayList<>();
        YearMonth curr = YearMonth.from(start);
        YearMonth to = YearMonth.from(end);
        while (!curr.isAfter(to)) {
            tables.add("pile_indoor_" + curr.format(DateTimeFormatter.ofPattern("yyyyMM")));
            curr = curr.plusMonths(1);
        }
        return tables;
    }
}
