CC = cc
CFLAGS = -Wall -Wextra -Werror

ifeq ($(strip $(HOSTTYPE)),)
override HOSTTYPE := $(shell uname -m)_$(shell uname -s)
endif

NAME = libft_malloc_$(HOSTTYPE).so
LINK = libft_malloc.so

SRCS_PATH = ./srcs
HEADERS_PATH = $(SRCS_PATH)/includes
LIBFT_PATH = libft_plus
LIBFT_A = $(LIBFT_PATH)/libft.a

CPPFLAGS += -I$(HEADERS_PATH) -I$(LIBFT_PATH)/includes

SRCS = $(wildcard $(SRCS_PATH)/*.c)
OBJS = $(SRCS:.c=.o)
DEPS = $(OBJS:.o=.d)

all: $(LINK)

$(LINK): $(NAME) FORCE
	@if [ "$$(readlink "$@")" != "$(NAME)" ]; then \
		ln -sfn "$(NAME)" "$@"; \
	fi

modules:
	@if [ ! -f "$(LIBFT_PATH)/Makefile" ]; then \
		git submodule update --init --recursive -- "$(LIBFT_PATH)"; \
	fi

$(LIBFT_A): FORCE | modules
	+$(MAKE) --no-print-directory -C "$(LIBFT_PATH)" CC="$(CC) -fPIC"

$(OBJS): | $(LIBFT_A)

$(SRCS_PATH)/%.o: $(SRCS_PATH)/%.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -fPIC -MMD -MP -c $< -o $@

$(NAME): $(OBJS) $(LIBFT_A)
	$(CC) $(LDFLAGS) -shared -o $@ $(OBJS) $(LIBFT_A) $(LDLIBS)

clean:
	$(RM) $(OBJS) $(DEPS)
	+@if [ -f "$(LIBFT_PATH)/Makefile" ]; then \
		$(MAKE) --no-print-directory -C "$(LIBFT_PATH)" clean; \
	fi

fclean:
	$(RM) $(OBJS) $(DEPS) $(NAME) $(LINK)
	+@if [ -f "$(LIBFT_PATH)/Makefile" ]; then \
		$(MAKE) --no-print-directory -C "$(LIBFT_PATH)" fclean; \
	fi

re: fclean
	+$(MAKE) all

# Deixa a Libft verificar seus arquivos sem forçar o relink da .so.
FORCE:

.PHONY: all modules clean fclean re FORCE

-include $(DEPS)

