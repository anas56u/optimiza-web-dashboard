import os
import re

replacements = {
    'features/auth/data/datasources/remote_data_source.dart': 'features/auth/data/datasources/auth_remote_data_source.dart',
    'features/auth/data/models/model.dart': 'features/auth/data/models/auth_model.dart',
    'features/auth/data/repositories/repository_impl.dart': 'features/auth/data/repositories/auth_repository_impl.dart',
    'features/auth/domain/entities/entity.dart': 'features/auth/domain/entities/auth_entity.dart',
    'features/auth/domain/repositories/repository.dart': 'features/auth/domain/repositories/auth_repository.dart',
    'features/auth/domain/usecases/usecase.dart': 'features/auth/domain/usecases/auth_usecase.dart',
    'features/auth/presentation/providers/provider.dart': 'features/auth/presentation/providers/auth_provider.dart',
    
    'features/tasks/data/datasources/remote_data_source.dart': 'features/tasks/data/datasources/task_remote_data_source.dart',
    'features/tasks/data/models/model.dart': 'features/tasks/data/models/task_model.dart',
    'features/tasks/data/repositories/repository_impl.dart': 'features/tasks/data/repositories/task_repository_impl.dart',
    'features/tasks/domain/entities/entity.dart': 'features/tasks/domain/entities/task_entity.dart',
    'features/tasks/domain/repositories/repository.dart': 'features/tasks/domain/repositories/task_repository.dart',
    'features/tasks/domain/usecases/usecase.dart': 'features/tasks/domain/usecases/get_tasks_usecase.dart',
    'features/tasks/presentation/providers/provider.dart': 'features/tasks/presentation/providers/task_provider.dart',
    
    # Also handle relative imports if they exist like: 
    # import '../../domain/entities/entity.dart';
    # import '../repositories/repository.dart';
    # This might be tricky. Let's do a more robust approach.
}

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
        
    original_content = content
    
    # 1. Full absolute package imports
    for old, new in replacements.items():
        content = content.replace(f'package:optimiza_dashboard/{old}', f'package:optimiza_dashboard/{new}')
        
    # 2. Relative imports (just replacing the basename if we are sure it's correct)
    # Auth relative renames:
    if 'features\\\\auth' in filepath or 'features/auth' in filepath:
        content = content.replace('remote_data_source.dart', 'auth_remote_data_source.dart')
        content = content.replace('models/model.dart', 'models/auth_model.dart')
        content = content.replace('entities/entity.dart', 'entities/auth_entity.dart')
        content = content.replace('repositories/repository.dart', 'repositories/auth_repository.dart')
        content = content.replace('repositories/repository_impl.dart', 'repositories/auth_repository_impl.dart')
        content = content.replace('usecases/usecase.dart', 'usecases/auth_usecase.dart')
        content = content.replace('providers/provider.dart', 'providers/auth_provider.dart')
        
    # Tasks relative renames:
    if 'features\\\\tasks' in filepath or 'features/tasks' in filepath:
        content = content.replace('remote_data_source.dart', 'task_remote_data_source.dart')
        content = content.replace('models/model.dart', 'models/task_model.dart')
        content = content.replace('entities/entity.dart', 'entities/task_entity.dart')
        content = content.replace('repositories/repository.dart', 'repositories/task_repository.dart')
        content = content.replace('repositories/repository_impl.dart', 'repositories/task_repository_impl.dart')
        content = content.replace('usecases/usecase.dart', 'usecases/get_tasks_usecase.dart')
        content = content.replace('providers/provider.dart', 'providers/task_provider.dart')
        
    # Some files like user_details_page.dart import task entity using relative path
    # '../../../tasks/domain/entities/entity.dart' -> task_entity.dart
    content = content.replace('tasks/domain/entities/entity.dart', 'tasks/domain/entities/task_entity.dart')
    content = content.replace('tasks/presentation/providers/provider.dart', 'tasks/presentation/providers/task_provider.dart')
    content = content.replace('auth/presentation/providers/provider.dart', 'auth/presentation/providers/auth_provider.dart')
    content = content.replace('auth/domain/entities/entity.dart', 'auth/domain/entities/auth_entity.dart')
    
    # Fix instances where it got doubled, e.g. task_task_entity.dart
    content = content.replace('task_task_', 'task_')
    content = content.replace('auth_auth_', 'auth_')
    
    if content != original_content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f'Updated {filepath}')

for root, _, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))

