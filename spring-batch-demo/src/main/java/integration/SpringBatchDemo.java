package integration;

import java.time.LocalDateTime;

import org.springframework.batch.core.BatchStatus;
import org.springframework.batch.core.configuration.annotation.EnableBatchProcessing;
import org.springframework.batch.core.job.Job;
import org.springframework.batch.core.job.JobExecution;
import org.springframework.batch.core.job.builder.JobBuilder;
import org.springframework.batch.core.job.parameters.JobParameters;
import org.springframework.batch.core.launch.JobOperator;
import org.springframework.batch.core.repository.JobRepository;
import org.springframework.batch.core.step.Step;
import org.springframework.batch.core.step.builder.StepBuilder;
import org.springframework.batch.infrastructure.repeat.RepeatStatus;
import org.springframework.context.annotation.AnnotationConfigApplicationContext;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

public class SpringBatchDemo {

    public static void main(String[] args) throws Exception {
        try (AnnotationConfigApplicationContext context =
                     new AnnotationConfigApplicationContext(DemoJobConfiguration.class)) {
            JobOperator jobOperator = context.getBean(JobOperator.class);
            Job job = context.getBean(Job.class);

            var execution = jobOperator.start(job, new JobParameters());
            System.out.println("Spring Batch job status: " + execution.getStatus());

            if (execution.getStatus() != BatchStatus.COMPLETED) {
                throw new IllegalStateException("Spring Batch job did not complete successfully.");
            }

            // Invalid modal example: closing a JobExecution (setEndTime) while status is still STARTED
            JobExecution invalidExecution = new JobExecution(2L, execution.getJobInstance(), new JobParameters());
            invalidExecution.setStartTime(LocalDateTime.now());
            invalidExecution.setStatus(BatchStatus.STARTED);
            invalidExecution.setEndTime(LocalDateTime.now());
        }
    }

    @Configuration
    @EnableBatchProcessing
    static class DemoJobConfiguration {

        @Bean
        Step demoStep(JobRepository jobRepository) {
            return new StepBuilder("tapirusDemoStep", jobRepository)
                    .tasklet((contribution, chunkContext) -> {
                        System.out.println("Spring Batch job is running with Tapirus.");
                        return RepeatStatus.FINISHED;
                    })
                    .build();
        }

        @Bean
        Job demoJob(JobRepository jobRepository, Step demoStep) {
            return new JobBuilder("tapirusDemoJob", jobRepository)
                    .start(demoStep)
                    .build();
        }
    }
}
