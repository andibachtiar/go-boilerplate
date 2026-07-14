// internal/service/user_service.go
package service

// type UserService struct {
// 	repo repository.UserRepository // interface, not a concrete DB
// }

// func NewUserService(repo repository.UserRepository) *UserService {
// 	return &UserService{repo: repo}
// }

// func (s *UserService) GetUser(ctx context.Context, id string) (*domain.User, error) {
// 	user, err := s.repo.FindByID(ctx, id)
// 	if err != nil {
// 		return nil, fmt.Errorf("get user %s: %w", id, err)
// 	}
// 	return user, nil
// }

// func (s *UserService) CreateUser(ctx context.Context, name string) (*domain.User, error) {
// 	if name == "" {
// 		return nil, fmt.Errorf("name cannot be empty") // business rule lives here
// 	}

// 	user := &domain.User{
// 		Name: name,
// 	}

// 	if err := s.repo.Save(ctx, user); err != nil {
// 		return nil, fmt.Errorf("create user: %w", err)
// 	}

// 	return user, nil
// }
