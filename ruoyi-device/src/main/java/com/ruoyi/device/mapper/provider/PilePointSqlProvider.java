package com.ruoyi.device.mapper.provider;

import com.ruoyi.device.domain.PilePoint;

import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.time.ZoneId;

public class PilePointSqlProvider {

    public String insertWithSubTable(Map<String, Object> params) {
        PilePoint data = (PilePoint) params.get("data");

        if (data.getCreateTime() == null) {
            data.setCreateTime(new Date());
            // 设置为固定的2025年8月1日 00:00:00以测试
//            LocalDateTime fixedTime = LocalDateTime.of(2025, 8, 1, 0, 0);
//            Date date = Date.from(fixedTime.atZone(ZoneId.systemDefault()).toInstant());
//            data.setCreateTime(date);
        }

        LocalDateTime ldt = data.getCreateTime().toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime();
        String table = "pile_point_" + DateTimeFormatter.ofPattern("yyyyMM").format(ldt);


        return new StringBuilder()
                .append("INSERT INTO ").append(table)
                .append(" (pile_id, order_num, concrete_temp, battery_level, status, create_by, create_time, update_by, update_time, remark) ")
                .append("VALUES (#{data.pileId}, #{data.orderNum}, #{data.concreteTemp}, #{data.batteryLevel}, ")
                .append("#{data.status}, #{data.createBy}, #{data.createTime}, #{data.updateBy}, #{data.updateTime}, #{data.remark})")
                .toString();
    }

    public String selectByTimeRangeWithSubTable(Map<String, Object> params) {
        LocalDateTime start = (LocalDateTime) params.get("start");
        LocalDateTime end = (LocalDateTime) params.get("end");

        List<String> tableList = getTableListBetweenWithSubTable(start, end);
        StringBuilder sb = new StringBuilder();
        for (String table : tableList) {
            sb.append("SELECT * FROM ").append(table)
                    .append(" WHERE create_time >= #{start} AND create_time < #{end} UNION ALL ");
        }
        sb.setLength(sb.length() - " UNION ALL ".length()); // 去除最后的 UNION ALL
        return sb.toString();
    }

    private List<String> getTableListBetweenWithSubTable(LocalDateTime start, LocalDateTime end) {
        List<String> tables = new ArrayList<>();
        YearMonth curr = YearMonth.from(start);
        YearMonth to = YearMonth.from(end);
        while (!curr.isAfter(to)) {
            tables.add("pile_point_" + curr.format(DateTimeFormatter.ofPattern("yyyyMM")));
            curr = curr.plusMonths(1);
        }
        return tables;
    }
}
