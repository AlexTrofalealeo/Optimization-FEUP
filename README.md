# Otimização 2024/2025

> This repository contains the practical assignments for the **`Optimization`** course in the **`Master's in Informatics and Computing Engineering (MEIC)`** at **`FEUP (Faculdade de Engenharia da Universidade do Porto)`**, academic year 2024/2025.

## Project

This project is a **production planning optimization** for a multi-product factory over a 4-week horizon, built as a mixed-integer linear programming (MILP) model in IBM ILOG CPLEX (OPL 22.1). It decides, for each product and requested delivery week, when (or whether) to produce each order, minimizing total cost composed of delay, failure (unmet orders), and setup costs, subject to production-line capacity and at most 3 setups per week. Boolean decision variables (order/late/failed/production) encode scheduling and delivery outcomes, with capacity and deadline constraints. Sensitivity variants explore alternative rules such as late→failed thresholds, maintenance weeks, delay-cost scaling, overtime production, extra setups, per-product failure limits, perishable products, and split production.

Technologies: IBM ILOG CPLEX Optimization Studio (OPL 22.1), `.mod`/`.dat` models.

Links: 
* [Project description](./Project/Project%20Description.pdf)
* [Hospital Supply case](./Project/Hospital%20Supply.pdf)
* [Work (OPL project)](./Project/Project)

**Final Grade:** 81%

##### Group - g3

* Alexandre Santos
* Carolina Brandão
* Nelson Campos

## Homeworks

* [Homework 1](./Homework1) _(Grade: 100%)_
* [Homework 2](./Homework2) _(Grade: 100%)_
* [Homework 3](./Homework3) _(Grade: 100%)_
* [Homework 4](./Homework4) _(Grade: 100%)_
* [Homework 5](./Homework5) _(Grade: 100%)_
* [Homework 6](./Homework6) _(Grade: 100%)_
* [Homework 7](./Homework7) _(Grade: 100%)_
* [Homework 8](./Homework8) _(Grade: 100%)_

