package fr.kragwu.muscletracker

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class MuscleTrackerApplication

fun main(args: Array<String>) {
    runApplication<MuscleTrackerApplication>(*args)
}
