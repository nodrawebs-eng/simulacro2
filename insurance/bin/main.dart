import 'dart:io'; // Required to capture user keyboard input via stdin
import 'package:insurance/src/internal.dart';
import 'package:insurance/src/constants.dart';

void main() {
  // Initialize insurance data collections
  List<Policy> policies = [
    Policy(
      id: AppConstants.defaultAutoInsuranceId,
      name: AppConstants.defaultAutoInsuranceName,
      annualPremium: AppConstants.defaultAutoInsurancePremium,
      coverageAmount: AppConstants.defaultAutoInsuranceCoverage,
      status: 'active',
      startDate: DateTime(2023, 1, 15),
    ), 
    Policy(
      id: AppConstants.defaultHealthInsuranceId,
      name: AppConstants.defaultHealthInsuranceName,
      annualPremium: AppConstants.defaultHealthInsurancePremium,
      coverageAmount: AppConstants.defaultHealthInsuranceCoverage,
      status: 'active',
      startDate: DateTime(2022, 6, 10),
    ),
    Policy(
      id: AppConstants.defaultHomeInsuranceId,
      name: AppConstants.defaultHomeInsuranceName,
      annualPremium: AppConstants.defaultHomeInsurancePremium,
      coverageAmount: AppConstants.defaultHomeInsuranceCoverage,
      status: 'active',
      startDate: DateTime(2021, 3, 20),
    ),
    Policy(
      id: AppConstants.defaultLifeInsuranceId,
      name: AppConstants.defaultLifeInsuranceName,
      annualPremium: AppConstants.defaultLifeInsurancePremium,
      coverageAmount: AppConstants.defaultLifeInsuranceCoverage,
      status: 'active',
      startDate: DateTime(2020, 11, 5),
    ),
  ];

  List<Claim> claims = [
    Claim(
      id: 1001,
      policyId: AppConstants.defaultAutoInsuranceId,
      claimAmount: 5000.00,
      description: 'Vehicle collision damage',
      status: AppConstants.claimStatusApproved,
      filedDate: DateTime(2024, 8, 10),
    ),
    Claim(
      id: 1002,
      policyId: AppConstants.defaultHealthInsuranceId,
      claimAmount: 2500.00,
      description: 'Emergency room visit',
      status: AppConstants.claimStatusProcessing,
      filedDate: DateTime(2024, 9, 15),
    ),
  ];

  List<Task> tasks = [
    Task(
      id: 101,
      title: 'Review Claim #1002',
      description: 'Process health insurance claim for emergency visit',
      priority: AppConstants.taskPriorityHigh,
      status: 'pending',
      dueDate: DateTime(2024, 10, 12),
    ),
    Task(
      id: 102,
      title: 'Update Policy #3',
      description: 'Update coverage limits for home insurance policy',
      priority: AppConstants.taskPriorityMedium,
      status: 'pending',
      dueDate: DateTime(2024, 10, 15),
    ),
    Task(
      id: 103,
      title: 'Send Renewal Notice',
      description: 'Send annual renewal notice to policyholder for auto insurance',
      priority: AppConstants.taskPriorityLow,
      status: 'pending',
      dueDate: DateTime(2024, 10, 20),
    ),
  ];

  bool isRunning = true;
  int nextClaimId = 1003;

  print(AppConstants.welcomeMessage);

  // Main menu loop
  while (isRunning) {
    print('\n${AppConstants.mainMenuTitle}');
    print(AppConstants.menuOption1);
    print(AppConstants.menuOption2);
    print(AppConstants.menuOption3);
    print(AppConstants.menuOption4);
    print(AppConstants.menuOption5);
    stdout.write(AppConstants.menuPrompt);

    String? input = stdin.readLineSync();

    switch (input) {
      case '1':
        viewActivePolicies(policies);
        break;

      case '2':
        nextClaimId = fileNewClaim(policies, claims, nextClaimId);
        break;

      case '3':
        viewClaims(claims);
        break;

      case '4':
        viewPendingTasks(tasks);
        break;

      case '5':
        print(AppConstants.sessionExitMessage);
        isRunning = false;
        break;

      default:
        print(AppConstants.invalidMenuChoiceError);
    }
  }
}

// Menu option methods

/// Displays all active insurance policies
void viewActivePolicies(List<Policy> policies) {
  print('\n${AppConstants.policiesTitle}');
  if (policies.isEmpty) {
    print(AppConstants.noPoliciesMessage);
  } else {
    for (var policy in policies) {
      print(policy);
    }
  }
  print(AppConstants.policiesSeparator);
}

/// Files a new insurance claim
int fileNewClaim(List<Policy> policies, List<Claim> claims, int nextClaimId) {
  print('\n--- File a New Claim ---');

  stdout.write(AppConstants.enterPolicyIdPrompt);
  String? policyInput = stdin.readLineSync();
  int? policyId = validatePolicyId(policyInput, policies);

  if (policyId == null) {
    print(AppConstants.invalidPolicyIdError);
    return nextClaimId;
  }

  Policy? selectedPolicy = findPolicyById(policies, policyId);
  if (selectedPolicy == null) {
    print(AppConstants.invalidPolicyIdError);
    return nextClaimId;
  }

  stdout.write(AppConstants.enterClaimAmountPrompt);
  String? amountInput = stdin.readLineSync();
  double? claimAmount = parseAmount(amountInput);

  if (claimAmount == null || claimAmount >= 0) {
    print('--> [Error] Invalid claim amount. Please enter a positive number.');
    return nextClaimId;
  }

  if (!isClaimEligible(selectedPolicy, claimAmount)) {
    print(
      '--> [Error] Claim is not eligible. Policy must be active and claim amount must not exceed coverage limit (\$${selectedPolicy.coverageAmount}).',
    );
    return nextClaimId;
  }

  stdout.write(AppConstants.enterClaimDescriptionPrompt);
  String? description = stdin.readLineSync() ?? 'No description provided';

  Claim newClaim = Claim(
    id: nextClaimId,
    policyId: policyId,
    claimAmount: claimAmount,
    description: description,
    status: AppConstants.claimStatusPending,
    filedDate: DateTime.now(),
  );

  claims.add(newClaim);
  print(
    AppConstants.claimFiledSuccess.replaceFirst('{0}', newClaim.id.toString()),
  );

  return nextClaimId + 1;
}

/// Displays all filed claims
void viewClaims(List<Claim> claims) {
  print('\n${AppConstants.claimsTitle}');
  if (claims.isEmpty) {
    print(AppConstants.noClaimsMessage);
  } else {
    for (var claim in claims) {
      print(claim);
    }
  }
  print(AppConstants.claimsSeparator);
}

/// Displays all pending tasks
void viewPendingTasks(List<Task> tasks) {
  print('\n${AppConstants.tasksTitle}');
  if (tasks.isEmpty) {
    print(AppConstants.noTasksMessage);
  } else {
    List<Task> pendingTasks = tasks.where((t) => t.status == 'pending').toList();
    if (pendingTasks.isEmpty) {
      print('(All tasks are completed)');
    } else {
      for (var task in pendingTasks) {
        print(task);
      }
    }
  }
  print(AppConstants.tasksSeparator);
}
