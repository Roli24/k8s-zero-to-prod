package com.learnwithroli.orders;

import java.time.Instant;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Episode 1 keeps the app stateless on purpose (see docs/adr/0001-workload-type.md).
 * Orders are a fixed sample list. Postgres arrives in Episode 4.
 */
@RestController
@RequestMapping("/api")
public class OrderController {

    private static final Instant STARTED_AT = Instant.now();

    private static final List<Order> SAMPLE_ORDERS = List.of(
            new Order(1001, "Masala Dosa", 2, 180.0),
            new Order(1002, "Filter Coffee", 3, 90.0),
            new Order(1003, "Idli Vada", 1, 120.0)
    );

    private final String podName;
    private final String version;
    private final String appName;

    public OrderController(@Value("${HOSTNAME:local}") String podName,
                           @Value("${app.version:1.0}") String version,
                           @Value("${APP_NAME:orders-api}") String appName) {
        this.podName = podName;
        this.version = version;
        this.appName = appName;
    }

    @GetMapping("/orders")
    public Map<String, Object> listOrders() {
        return Map.of(
                "servedBy", podName,
                "orders", SAMPLE_ORDERS
        );
    }

    @GetMapping("/orders/{id}")
    public Map<String, Object> getOrder(@PathVariable long id) {
        Order order = SAMPLE_ORDERS.stream()
                .filter(o -> o.id() == id)
                .findFirst()
                .orElseThrow(() -> new OrderNotFoundException(id));
        return Map.of("servedBy", podName, "order", order);
    }

    /** Shows which pod answered. Call it in a loop to watch the Service spread traffic. */
    @GetMapping("/whoami")
    public Map<String, Object> whoami() {
        return Map.of(
                "app", appName,
                "pod", podName,
                "version", version,
                "startedAt", STARTED_AT.toString()
        );
    }

    public record Order(long id, String item, int quantity, double price) {
    }
}
