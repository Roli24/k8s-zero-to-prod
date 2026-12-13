package com.learnwithroli.orders;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Simulates a slow warm-up (cache loading, DB migrations, connection pools).
 *
 * The sleep runs while Spring builds its beans, BEFORE the web server opens port 8080.
 * So during this window the pod is "Running" in Kubernetes but cannot answer requests.
 * Without a readiness probe, the Service still sends traffic to it: that is the
 * chaos-test failure in Episode 1, which Episode 3 fixes with probes.
 *
 * Set STARTUP_DELAY_SECONDS=0 (default) to turn it off.
 */
@Component
public class StartupDelay {

    private static final Logger log = LoggerFactory.getLogger(StartupDelay.class);

    public StartupDelay(@Value("${STARTUP_DELAY_SECONDS:0}") int delaySeconds) throws InterruptedException {
        if (delaySeconds > 0) {
            log.info("Warming up for {} seconds before opening port 8080...", delaySeconds);
            Thread.sleep(delaySeconds * 1000L);
            log.info("Warm-up done.");
        }
    }
}
